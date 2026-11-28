import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../models/entitlement.dart';
import '../../services/file_api.dart';
import '../../services/story_api.dart';
import '../biography/biographies_page.dart';

/// 故事编辑页：新建/编辑 + AI 润色（POST /stories、PUT /stories/{id}、
/// POST /stories/{id}/polish），并支持给故事附加图片。
///
/// 图片走统一的文件预签名上传链路（upload-url -> 直传 -> complete），
/// 再通过 POST /stories/{storyId}/images 把文件挂到故事上。
class StoryEditorPage extends StatefulWidget {
  const StoryEditorPage({super.key, this.storyId, this.entitlements});

  final int? storyId;
  final Entitlements? entitlements;

  @override
  State<StoryEditorPage> createState() => _StoryEditorPageState();
}

class _StoryEditorPageState extends State<StoryEditorPage> {
  final _title = TextEditingController();
  final _content = TextEditingController();
  int? _storyId;
  List<Map<String, dynamic>> _images = [];
  bool _loading = false;
  bool _saving = false;
  bool _uploading = false;
  String? _error;
  String? _status;

  @override
  void initState() {
    super.initState();
    _storyId = widget.storyId;
    if (widget.storyId != null) _load();
  }

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final story = await StoryApi.instance.detail(_storyId!);
      if (!mounted) return;
      _title.text = story['title']?.toString() ?? '';
      _content.text = story['polishedText']?.toString() ??
          story['rawText']?.toString() ?? '';
      _status = story['status']?.toString();
      await _loadImages();
      setState(() => _loading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  Future<void> _loadImages() async {
    if (_storyId == null) return;
    try {
      final images = await StoryApi.instance.listStoryImages(_storyId!);
      if (!mounted) return;
      setState(() => _images = images.whereType<Map<String, dynamic>>().toList());
    } catch (_) {}
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    setState(() { _saving = true; _error = null; });
    try {
      if (_storyId == null) {
        final created = await StoryApi.instance.create({
          'title': _title.text.trim(),
          'content': _content.text,
        });
        if (!mounted) return;
        _storyId = (created['storyId'] as num).toInt();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(l.storyCreated('$_storyId'))));
      } else {
        await StoryApi.instance.update(_storyId!, {
          'title': _title.text.trim(),
          'content': _content.text,
        });
        if (!mounted) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.storySaved)));
      }
      if (mounted) {
        final navigator = Navigator.of(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(l.storySavedAndNext),
          action: SnackBarAction(
            label: l.actionCreateBiography,
            onPressed: () => navigator.push(
              MaterialPageRoute(builder: (_) => const BiographiesPage()),
            ),
          ),
          duration: const Duration(seconds: 4),
        ));
        navigator.pop();
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// 从相册选图并附加到当前故事；若故事尚未创建，则先保存草稿再挂图。
  Future<void> _addImage() async {
    final l = AppLocalizations.of(context);
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1600,
    );
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    setState(() { _uploading = true; _error = null; });
    try {
      if (_storyId == null) {
        final created = await StoryApi.instance.create({
          'title': _title.text.trim(),
          'content': _content.text,
        });
        if (!mounted) return;
        _storyId = (created['storyId'] as num).toInt();
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(l.storyCreated('$_storyId'))));
      }
      final fileId = await FileApi.instance.uploadFile(
        fileName: picked.name,
        contentType: 'image/jpeg',
        fileSize: bytes.length,
        bytes: bytes,
        purpose: 'STORY_IMAGE',
      );
      await StoryApi.instance.addStoryImage(_storyId!, fileId: fileId);
      await _loadImages();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.storyImageAdded)));
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _removeImage(int imageId) async {
    if (_storyId == null) return;
    try {
      await StoryApi.instance.deleteStoryImage(_storyId!, imageId);
      await _loadImages();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  /// 把当前故事通过系统分享面板发给其他应用/联系人。
  Future<void> _shareStory() async {
    final l = AppLocalizations.of(context);
    final title = _title.text.trim().isNotEmpty ? _title.text.trim() : 'Untitled';
    final content = _content.text.trim();
    try {
      await Share.share('$title\n\n$content', subject: l.shareStory);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l.shareStoryFailed(e.toString()))));
      }
    }
  }

  /// AI 深度润色：202 异步任务，轮询详情拿 polishedText。
  Future<void> _polish() async {
    setState(() { _saving = true; _error = null; });
    try {
      final accepted = await StoryApi.instance.polish(_storyId!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('AI 润色已开始 (taskId=${accepted['taskId']})')));
      // 轮询详情，直到出现 polishedText 或失败
      for (var i = 0; i < 30; i++) {
        await Future.delayed(const Duration(seconds: 2));
        if (!mounted) return;
        final story = await StoryApi.instance.detail(_storyId!);
        final polished = story['polishedText'];
        if (polished != null && polished.toString().isNotEmpty) {
          _content.text = polished.toString();
          setState(() => _status = story['status']?.toString());
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('AI 润色完成')));
          break;
        }
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  bool _entitlementsPremium() => widget.entitlements?.premium ?? false;

  Widget _imageTile(Map<String, dynamic> img) {
    final imageId = (img['imageId'] as num).toInt();
    final imageUrl = img['imageUrl']?.toString() ?? '';
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            border: Border.all(color: Colors.grey.shade400),
            borderRadius: BorderRadius.circular(8),
          ),
          child: imageUrl.isEmpty
              ? const Icon(Icons.image, color: Colors.grey)
              : Image.network(imageUrl, fit: BoxFit.cover),
        ),
        Positioned(
          right: 2,
          top: 2,
          child: GestureDetector(
            onTap: () => _removeImage(imageId),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 18),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final entitlements = widget.entitlements;
    final showPolish = entitlements == null || _entitlementsPremium();
    return Scaffold(
      appBar: AppBar(
        title: Text(_storyId == null ? l.storyCreateTitle : l.storyEditTitle),
        actions: [
          if (_storyId != null && showPolish)
            IconButton(
              tooltip: l.storyPolishTooltip,
              icon: _saving || _uploading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.auto_fix_high,
                      color: Colors.green),
              onPressed: _saving || _uploading ? null : _polish,
            ),
          IconButton(
            tooltip: l.shareVia,
            icon: const Icon(Icons.share),
            onPressed: _saving || _uploading || _storyId == null
                ? null
                : _shareStory,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                // 图片区
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(children: [
                      const Icon(Icons.image, size: 18),
                      const SizedBox(width: 6),
                      Text(l.storyImagesTitle,
                          style: Theme.of(context).textTheme.titleSmall),
                    ]),
                    if (_uploading)
                      const SizedBox(
                          width: 16, height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2)),
                    TextButton.icon(
                      onPressed: _saving || _uploading ? null : _addImage,
                      icon: const Icon(Icons.add_a_photo, size: 18),
                      label: Text(l.storyAddImage),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (_images.isNotEmpty)
                  SizedBox(
                    height: 90,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        for (final img in _images)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: _imageTile(img),
                          ),
                      ],
                    ),
                  ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(_error!,
                        style: const TextStyle(color: Colors.red)),
                  ),
                const SizedBox(height: 12),
                TextField(
                  controller: _title,
                  decoration: InputDecoration(
                      labelText: l.storyTitleField,
                      border: const OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: TextField(
                    controller: _content,
                    maxLines: null,
                    expands: true,
                    textAlignVertical: TextAlignVertical.top,
                    decoration: InputDecoration(
                        labelText: l.storyContentField,
                        alignLabelWithHint: true,
                        border: const OutlineInputBorder()),
                  ),
                ),
                if (_status != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(l.storyStatus(_status!),
                          style: Theme.of(context).textTheme.bodySmall),
                    ),
                  ),
                if (_saving)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(children: [
                      const SizedBox(
                          width: 16, height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2)),
                      const SizedBox(width: 10),
                      Text(l.storyPolishing,
                          style: Theme.of(context).textTheme.bodySmall),
                    ]),
                  ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _saving || _uploading ? null : _save,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: _saving || _uploading
                        ? const SizedBox(width: 20, height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : Text(l.actionSave),
                  ),
                ),
              ]),
            ),
    );
  }
}

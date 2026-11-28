import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../services/biography_api.dart';

/// 章节列表页（GET /biographies/{id}/chapters、GET progress 轮询）。
class ChaptersPage extends StatefulWidget {
  const ChaptersPage({super.key, required this.biographyId});

  final int biographyId;

  @override
  State<ChaptersPage> createState() => _ChaptersPageState();
}

class _ChaptersPageState extends State<ChaptersPage> {
  List<Map<String, dynamic>> _chapters = [];
  Map<String, dynamic>? _detail;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final detail = await BiographyApi.instance.detail(widget.biographyId);
      final chapters = await BiographyApi.instance.chapters(widget.biographyId);
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _chapters = chapters is List
            ? chapters.whereType<Map<String, dynamic>>().toList()
            : [];
        _loading = false;
      });
      // 生成中则轮询进度
      if (detail['status']?.toString() == 'GENERATING') {
        _pollProgress();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  Future<void> _pollProgress() async {
    for (var i = 0; i < 60; i++) {
      await Future.delayed(const Duration(seconds: 3));
      try {
        final p = await BiographyApi.instance.progress(widget.biographyId);
        if (!mounted) return;
        final status = p['status']?.toString();
        if (status != 'GENERATING') {
          _load();
          return;
        }
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
          title: Text(_detail?['title']?.toString() ?? l.chaptersTitle)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.all(12),
                    children: [
                      if (_detail?['status']?.toString() == 'GENERATING')
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(children: [
                            const SizedBox(width: 18, height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2)),
                            const SizedBox(width: 12),
                            Expanded(child: Text(l.chaptersGenerating)),
                          ]),
                        ),
                      ..._chapters.map((c) => Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                  child: Text('${c['chapterNo'] ?? ''}')),
                              title: Text(c['title']?.toString() ?? ''),
                              subtitle: Text(l.chaptersWordCount(
                                  c['status']?.toString() ?? '',
                                  '${c['wordCount'] ?? 0}')),
                            ),
                          )),
                      if (_chapters.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(l.chaptersEmpty),
                        ),
                    ],
                  ),
                ),
    );
  }
}

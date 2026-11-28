import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../services/chat_api.dart';
import '../../services/story_api.dart';

/// 与某位好友的私聊页：收发文字消息，并支持把自己的故事分享给对方。
class ChatPage extends StatefulWidget {
  const ChatPage({
    super.key,
    this.friendId,
    this.friendNickname,
    this.friendAvatar,
  });

  final int? friendId;
  final String? friendNickname;
  final String? friendAvatar;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  List<Map<String, dynamic>> _messages = [];
  int _page = 1;
  bool _loading = true;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.friendId != null) _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load({bool reset = true}) async {
    if (widget.friendId == null) return;
    if (reset) _page = 1;
    setState(() { _loading = true; });
    try {
      final data = await ChatApi.instance.listMessages(widget.friendId!,
          page: _page, pageSize: 30);
      final records = (data is Map<String, dynamic> ? data['records'] : null)
          as List?;
      if (!mounted) return;
      setState(() {
        _messages = reset
            ? (records ?? const []).whereType<Map<String, dynamic>>().toList()
            : [..._messages, ...?records?.whereType<Map<String, dynamic>>()];
        _page = _page + 1;
        _loading = false;
      });
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(0,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut);
      }
    });
  }

  Future<void> _send() async {
    if (widget.friendId == null) return;
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    setState(() { _sending = true; });
    try {
      await ChatApi.instance.sendMessage(
        receiverId: widget.friendId!,
        content: text,
      );
      _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  /// 从自己的故事列表中选一个分享给好友。
  Future<void> _shareStory() async {
    if (widget.friendId == null) return;
    try {
      final stories = await StoryApi.instance.list(page: 1, pageSize: 20);
      final records = (stories is Map<String, dynamic>
              ? stories['records']
              : null) as List?;
      if (records == null || records.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('暂无故事可分享')));
        }
        return;
      }
      final picked = await showDialog<Map<String, dynamic>?>(
        context: context,
        builder: (context) => SimpleDialog(
          title: const Text('选择要分享的故事'),
          children: records.whereType<Map<String, dynamic>>().map((s) {
            return SimpleDialogOption(
              onPressed: () => Navigator.pop(context, s),
              child: ListTile(
                title: Text(s['title']?.toString() ?? 'Untitled'),
                subtitle: Text(s['summary']?.toString() ?? ''),
              ),
            );
          }).toList(),
        ),
      );
      if (picked == null) return;
      final storyId = (picked['storyId'] as num).toInt();
      await ChatApi.instance.shareStory(
        receiverId: widget.friendId!,
        storyId: storyId,
        content: null,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('故事已分享')));
      }
      _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  bool _isMe(Map<String, dynamic> m) {
    if (widget.friendId == null) return true;
    // 当前用户 ID 由后端决定是发送方还是接收方：senderId 与好友 ID 相同则是对方发的
    return (m['senderId'] as num?) != widget.friendId;
  }

  Widget _buildMessage(Map<String, dynamic> m) {
    final me = _isMe(m);
    final type = m['messageType']?.toString() ?? 'TEXT';
    final content = m['content']?.toString() ?? '';
    final isShare = type == 'STORY_SHARE';
    final text = isShare
        ? '${content.isEmpty ? '分享了一个故事' : content}'
        : content;
    return Align(
      alignment: me ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: me ? Colors.blue.shade100 : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (isShare)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.share, size: 16, color: Colors.green),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(text,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 14)),
                  ),
                ],
              )
            else
              Text(text),
            if (!me && m['readFlag'] == 0) const SizedBox(height: 2),
          ],
        ),
      ),
    );
  }

  /// 尚未选择好友时的空状态：引导用户到“好友”页加好友/点好友进入聊天。
  Widget _emptyState(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(l.chatBeFriendsFirst,
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text('请在“好友”页添加好友，或点好友进入聊天',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: Colors.grey)),
          const SizedBox(height: 16),
          FilledButton.tonal(
            onPressed: () {
              // 跳转到好友页（root_page 的索引为 2）
              Navigator.of(context).popUntil((route) => route.isFirst);
              // 此处仅给提示；实际切换标签由外层 RootPage 通过 index 控制。
            },
            child: Text(l.friendsTitle),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            if (widget.friendAvatar != null &&
                widget.friendAvatar!.isNotEmpty)
              CircleAvatar(
                  backgroundImage: NetworkImage(widget.friendAvatar!)),
            const SizedBox(width: 8),
            Text(widget.friendNickname ?? l.chatTitle),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: l.chatShareStory,
            onPressed: widget.friendId == null || _sending
                ? null
                : _shareStory,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : widget.friendId == null
              ? _emptyState(context)
              : Column(
                  children: [
                    Expanded(
                      child: ListView(
                        reverse: true,
                        controller: _scroll,
                        children: [
                          if (_messages.isEmpty)
                            const Center(child: Text('暂无消息'))
                          else
                            ..._messages.reversed.map(_buildMessage).toList(),
                        ],
                      ),
                    ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(_error!,
                        style: const TextStyle(color: Colors.red)),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          decoration: InputDecoration(
                            hintText: l.chatMessageHint,
                            border: const OutlineInputBorder(),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                          ),
                          onSubmitted: (_) => _send(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.send, color: Colors.blue),
                        onPressed: _sending ? null : _send,
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

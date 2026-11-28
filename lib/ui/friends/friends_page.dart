import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../services/friend_api.dart';
import '../chat/chat_page.dart';

/// 好友页：我的好友列表、加好友、待处理好友申请。
class FriendsPage extends StatefulWidget {
  const FriendsPage({super.key});

  @override
  State<FriendsPage> createState() => _FriendsPageState();
}

class _FriendsPageState extends State<FriendsPage> {
  List<Map<String, dynamic>> _friends = [];
  List<Map<String, dynamic>> _requests = [];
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
      final friends = await FriendApi.instance.listFriends();
      final requests = await FriendApi.instance.listPendingRequests();
      if (!mounted) return;
      setState(() {
        _friends = friends.whereType<Map<String, dynamic>>().toList();
        _requests = requests.whereType<Map<String, dynamic>>().toList();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  Future<void> _addFriendDialog() async {
    final l = AppLocalizations.of(context);
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.friendsAdd),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: l.friendsAccountHint,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: Text(l.actionCancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true),
              child: Text(l.friendsSendRequest)),
        ],
      ),
    );
    if (ok != true) return;
    final account = controller.text.trim();
    if (account.isEmpty) return;
    try {
      await FriendApi.instance.addFriend(account);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.friendAdded)));
      _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _respondRequest(int requestId, int fromUserId, bool accept) async {
    try {
      if (accept) {
        await FriendApi.instance.acceptFriend(fromUserId);
      } else {
        await FriendApi.instance.rejectFriend(fromUserId);
      }
      _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _removeFriend(int friendId) async {
    try {
      await FriendApi.instance.removeFriend(friendId);
      _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Widget _buildFriendItem(Map<String, dynamic> f) {
    final l = AppLocalizations.of(context);
    final friendId = (f['userId'] as num).toInt();
    final nickname = f['nickname']?.toString() ?? 'Unknown';
    final avatar = f['avatarUrl']?.toString();
    return ListTile(
      leading: CircleAvatar(
        backgroundImage: avatar == null || avatar.isEmpty
            ? null
            : NetworkImage(avatar) as ImageProvider?,
        child: avatar == null || avatar.isEmpty ? const Icon(Icons.person) : null,
      ),
      title: Text(nickname),
      subtitle: Text(l.friendAccepted),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.chat, color: Colors.green),
            tooltip: l.chatTitle,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => ChatPage(
                friendId: friendId,
                friendNickname: nickname,
                friendAvatar: avatar,
              ))),
          ),
          IconButton(
            icon: const Icon(Icons.person_remove, color: Colors.red),
            tooltip: l.friendsRemove,
            onPressed: () => _removeFriend(friendId),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestItem(Map<String, dynamic> r) {
    final l = AppLocalizations.of(context);
    final requestId = (r['requestId'] as num).toInt();
    final fromUserId = (r['fromUserId'] as num).toInt();
    final nickname = r['fromNickname']?.toString() ?? 'Unknown';
    return ListTile(
      title: Text(nickname),
      subtitle: Text(l.friendsPending),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FilledButton.tonal(
            onPressed: () => _respondRequest(requestId, fromUserId, true),
            child: Text(l.friendsAccept),
          ),
          const SizedBox(width: 8),
          FilledButton.tonal(
            onPressed: () => _respondRequest(requestId, fromUserId, false),
            child: Text(l.friendsReject),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.friendsTitle)),
      floatingActionButton: FloatingActionButton(
        onPressed: _addFriendDialog,
        child: const Icon(Icons.person_add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : ListView(
                  children: [
                    // 我的好友
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(l.friendsTitle,
                              style: Theme.of(context).textTheme.titleLarge),
                          if (_friends.isNotEmpty)
                            Text('(${_friends.length})',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: Colors.grey)),
                        ],
                      ),
                    ),
                    if (_friends.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: Text('暂无好友，点右上角“加好友”开始')),
                      )
                    else
                      ..._friends.map(_buildFriendItem).toList(),
                    const Divider(height: 1),
                    // 待处理申请
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(l.friendsPending,
                              style: Theme.of(context).textTheme.titleLarge),
                          if (_requests.isNotEmpty)
                            Text('(${_requests.length})',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: Colors.grey)),
                        ],
                      ),
                    ),
                    if (_requests.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: Text('暂无待处理好友申请')),
                      )
                    else
                      ..._requests.map(_buildRequestItem).toList(),
                  ],
                ),
    );
  }
}

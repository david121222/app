import '../core/api/api_client.dart';

/// 好友聊天接口（/api/v1/chat）。
class ChatApi {
  ChatApi._();
  static final ChatApi instance = ChatApi._();

  final _http = ApiClient.instance;

  /// POST /api/v1/chat/messages。
  Future<Map<String, dynamic>> sendMessage({
    required int receiverId,
    required String content,
    int? storyId,
  }) async {
    final body = <String, dynamic>{
      'receiverId': receiverId,
      'content': content,
    };
    if (storyId != null) body['storyId'] = storyId;
    final data = await _http.post('/chat/messages', body);
    return data is Map<String, dynamic> ? data : const {};
  }

  /// POST /api/v1/chat/messages/share-story。
  Future<Map<String, dynamic>> shareStory({
    required int receiverId,
    required int storyId,
    String? content,
  }) async {
    final body = <String, dynamic>{
      'receiverId': receiverId,
      'storyId': storyId,
    };
    if (content != null && content.isNotEmpty) body['content'] = content;
    final data = await _http.post('/chat/messages/share-story', body);
    return data is Map<String, dynamic> ? data : const {};
  }

  /// GET /api/v1/chat/messages/{friendId}。
  Future<dynamic> listMessages(int friendId,
      {int page = 1, int pageSize = 20}) async {
    return _http.get('/chat/messages/$friendId', {
      'page': '$page',
      'pageSize': '$pageSize',
    });
  }

  /// PUT /api/v1/chat/messages/{messageId}/read。
  Future<void> markRead(int messageId) =>
      _http.put('/chat/messages/$messageId/read', {});
}

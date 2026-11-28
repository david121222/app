import '../core/api/api_client.dart';

/// 好友接口（/api/v1/friends）。
class FriendApi {
  FriendApi._();
  static final FriendApi instance = FriendApi._();

  final _http = ApiClient.instance;

  /// GET /api/v1/friends。
  Future<List<dynamic>> listFriends() async {
    final data = await _http.get('/friends');
    return (data is List ? data : const <dynamic>[]).cast<dynamic>();
  }

  /// GET /api/v1/friends/requests。
  Future<List<dynamic>> listPendingRequests() async {
    final data = await _http.get('/friends/requests');
    return (data is List ? data : const <dynamic>[]).cast<dynamic>();
  }

  /// POST /api/v1/friends。
  Future<Map<String, dynamic>> addFriend(String account) async {
    final data = await _http.post('/friends', {'account': account});
    return data is Map<String, dynamic> ? data : const {};
  }

  /// PUT /api/v1/friends/{friendId}/accept。
  Future<Map<String, dynamic>> acceptFriend(int friendId) async {
    final data = await _http.put('/friends/$friendId/accept', {});
    return data is Map<String, dynamic> ? data : const {};
  }

  /// PUT /api/v1/friends/{friendId}/reject。
  Future<Map<String, dynamic>> rejectFriend(int friendId) async {
    final data = await _http.put('/friends/$friendId/reject', {});
    return data is Map<String, dynamic> ? data : const {};
  }

  /// DELETE /api/v1/friends/{friendId}。
  Future<void> removeFriend(int friendId) => _http.delete('/friends/$friendId');
}

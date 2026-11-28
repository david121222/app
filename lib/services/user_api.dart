import '../core/api/api_client.dart';

/// 用户接口（GET/PUT /api/v1/users/me、statistics）。
class UserApi {
  UserApi._();
  static final UserApi instance = UserApi._();

  final _http = ApiClient.instance;

  /// GET /api/v1/users/me。
  Future<Map<String, dynamic>> me() async {
    final data = await _http.get('/users/me');
    return data is Map<String, dynamic> ? data : const {};
  }

  /// PUT /api/v1/users/me。
  Future<Map<String, dynamic>> updateMe(Map<String, dynamic> body) async {
    final data = await _http.put('/users/me', body);
    return data is Map<String, dynamic> ? data : const {};
  }

  /// GET /api/v1/users/me/statistics。
  Future<Map<String, dynamic>> statistics() async {
    final data = await _http.get('/users/me/statistics');
    return data is Map<String, dynamic> ? data : const {};
  }

  /// DELETE /api/v1/users/me。
  Future<void> deleteMe(String? reason) =>
      _http.delete('/users/me', {'reason': reason});
}

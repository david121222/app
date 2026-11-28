import '../core/api/api_client.dart';

/// 首页聚合接口 GET /api/v1/home（设计文档 §126）。
class HomeApi {
  HomeApi._();
  static final HomeApi instance = HomeApi._();

  final _http = ApiClient.instance;

  Future<Map<String, dynamic>> home() async {
    final data = await _http.get('/home');
    return data is Map<String, dynamic> ? data : const {};
  }
}

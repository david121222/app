import '../core/api/api_client.dart';

/// 传记与章节接口（设计文档 §106 - §111）。
class BiographyApi {
  BiographyApi._();
  static final BiographyApi instance = BiographyApi._();

  final _http = ApiClient.instance;

  /// POST /api/v1/biographies。
  Future<Map<String, dynamic>> create(Map<String, dynamic> body) async {
    final data = await _http.post('/biographies', body);
    return data is Map<String, dynamic> ? data : const {};
  }

  /// GET /api/v1/biographies。
  Future<dynamic> list({int page = 1, int pageSize = 20}) =>
      _http.get('/biographies', {'page': '$page', 'pageSize': '$pageSize'});

  /// GET /api/v1/biographies/{id}。
  Future<Map<String, dynamic>> detail(int biographyId) async {
    final data = await _http.get('/biographies/$biographyId');
    return data is Map<String, dynamic> ? data : const {};
  }

  /// POST /api/v1/biographies/{id}/generate（202 + taskId）。
  Future<Map<String, dynamic>> generate(int biographyId) async {
    final data = await _http.post('/biographies/$biographyId/generate');
    return data is Map<String, dynamic> ? data : const {};
  }

  /// POST /api/v1/biographies/{id}/regenerate（重新生成 = generate）。
  Future<Map<String, dynamic>> regenerate(int biographyId) async {
    final data = await _http.post('/biographies/$biographyId/regenerate');
    return data is Map<String, dynamic> ? data : const {};
  }

  /// GET /api/v1/biographies/{id}/progress。
  Future<Map<String, dynamic>> progress(int biographyId) async {
    final data = await _http.get('/biographies/$biographyId/progress');
    return data is Map<String, dynamic> ? data : const {};
  }

  /// GET /api/v1/biographies/{id}/chapters。
  Future<dynamic> chapters(int biographyId) =>
      _http.get('/biographies/$biographyId/chapters');

  /// GET /api/v1/biographies/{id}/chapters/{chapterId}。
  Future<Map<String, dynamic>> chapterDetail(int biographyId, int chapterId) async {
    final data = await _http.get('/biographies/$biographyId/chapters/$chapterId');
    return data is Map<String, dynamic> ? data : const {};
  }

  /// PUT /api/v1/biographies/{id}/chapters/{chapterId}。
  Future<void> updateChapter(int biographyId, int chapterId, Map<String, dynamic> body) =>
      _http.put('/biographies/$biographyId/chapters/$chapterId', body);

  /// DELETE /api/v1/biographies/{id}。
  Future<void> delete(int biographyId) => _http.delete('/biographies/$biographyId');
}

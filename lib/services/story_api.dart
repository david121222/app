import '../core/api/api_client.dart';

/// 故事接口（设计文档 §89 - §94、§122 - §124）。
class StoryApi {
  StoryApi._();
  static final StoryApi instance = StoryApi._();

  final _http = ApiClient.instance;

  /// POST /api/v1/stories。
  Future<Map<String, dynamic>> create(Map<String, dynamic> body) async {
    final data = await _http.post('/stories', body);
    return data is Map<String, dynamic> ? data : const {};
  }

  /// GET /api/v1/stories。
  Future<dynamic> list({
    int page = 1,
    int pageSize = 20,
    String? keyword,
    String? lifeStage,
    String? status,
  }) {
    return _http.get('/stories', {
      'page': '$page',
      'pageSize': '$pageSize',
      if (keyword != null && keyword.isNotEmpty) 'keyword': keyword,
      if (lifeStage != null && lifeStage.isNotEmpty) 'lifeStage': lifeStage,
      if (status != null && status.isNotEmpty) 'status': status,
    });
  }

  /// GET /api/v1/stories/{id}。
  Future<Map<String, dynamic>> detail(int storyId) async {
    final data = await _http.get('/stories/$storyId');
    return data is Map<String, dynamic> ? data : const {};
  }

  /// PUT /api/v1/stories/{id}。
  Future<Map<String, dynamic>> update(int storyId, Map<String, dynamic> body) async {
    final data = await _http.put('/stories/$storyId', body);
    return data is Map<String, dynamic> ? data : const {};
  }

  /// DELETE /api/v1/stories/{id}。
  Future<void> delete(int storyId) => _http.delete('/stories/$storyId');

  /// POST /api/v1/stories/{id}/polish（202 + taskId）。
  Future<Map<String, dynamic>> polish(int storyId) async {
    final data = await _http.post('/stories/$storyId/polish');
    return data is Map<String, dynamic> ? data : const {};
  }

  /// GET /api/v1/stories/{id}/versions。
  Future<dynamic> versions(int storyId) => _http.get('/stories/$storyId/versions');

  /// GET /api/v1/stories/{id}/timeline。
  Future<dynamic> timeline(int storyId) => _http.get('/stories/$storyId/timeline');

  /// POST /api/v1/stories/{id}/images 给故事添加图片。
  Future<Map<String, dynamic>> addStoryImage(int storyId,
      {required String fileId, int? sortNo}) async {
    final body = <String, dynamic>{'fileId': fileId};
    if (sortNo != null) body['sortNo'] = sortNo;
    final data = await _http.post('/stories/$storyId/images', body);
    return data is Map<String, dynamic> ? data : const {};
  }

  /// GET /api/v1/stories/{id}/images 列出故事图片。
  Future<List<dynamic>> listStoryImages(int storyId) async {
    final data = await _http.get('/stories/$storyId/images');
    return (data is List ? data : const <dynamic>[]).cast<dynamic>();
  }

  /// DELETE /api/v1/stories/{storyId}/images/{imageId} 删除故事图片。
  Future<void> deleteStoryImage(int storyId, int imageId) =>
      _http.delete('/stories/$storyId/images/$imageId');
}

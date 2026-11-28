import '../core/api/api_client.dart';

/// 录音接口（设计文档 §102 - §105）。
class RecordingApi {
  RecordingApi._();
  static final RecordingApi instance = RecordingApi._();

  final _http = ApiClient.instance;

  /// POST /api/v1/recordings。
  Future<Map<String, dynamic>> create({
    int? topicId,
    required String fileId,
    int? durationSeconds,
    String language = 'zh-CN',
  }) async {
    final data = await _http.post('/recordings', {
      if (topicId != null) 'topicId': topicId,
      'fileId': fileId,
      if (durationSeconds != null) 'durationSeconds': durationSeconds,
      'language': language,
    });
    return data is Map<String, dynamic> ? data : const {};
  }

  /// POST /api/v1/recordings/{id}/transcribe（202 + taskId）。
  Future<Map<String, dynamic>> transcribe(int recordingId) async {
    final data = await _http.post('/recordings/$recordingId/transcribe');
    return data is Map<String, dynamic> ? data : const {};
  }

  /// GET /api/v1/recordings/{id}/transcript。
  Future<Map<String, dynamic>> transcript(int recordingId) async {
    final data = await _http.get('/recordings/$recordingId/transcript');
    return data is Map<String, dynamic> ? data : const {};
  }
}

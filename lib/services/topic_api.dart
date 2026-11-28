import '../core/api/api_client.dart';
import '../core/locale_controller.dart';

/// 选题接口（设计文档 §87 - §88）。
class TopicApi {
  TopicApi._();
  static final TopicApi instance = TopicApi._();

  final _http = ApiClient.instance;

  /// GET /api/v1/topics/today（不存在则自动生成）。
  ///
  /// language 跟随 App 界面语言：英文界面出英文问题，中文界面出中文问题。
  Future<Map<String, dynamic>?> today() async {
    final language =
        LocaleController.instance.isChinese ? 'zh-CN' : 'en-US';
    final data = await _http.get('/topics/today', {'language': language});
    return data is Map<String, dynamic> ? data : null;
  }

  /// GET /api/v1/topics。
  Future<dynamic> list({
    int page = 1,
    int pageSize = 20,
    String? date,
    String? lifeStage,
  }) {
    final query = <String, String>{
      'page': '$page',
      'pageSize': '$pageSize',
      if (date != null) 'date': date,
      if (lifeStage != null) 'lifeStage': lifeStage,
    };
    return _http.get('/topics', query);
  }

  /// POST /api/v1/topics/{id}/skip。
  /// 可能抛出：409 TOPIC_ALREADY_COMPLETED、409 DATA_CONFLICT（幂等重复请求）
  Future<void> skip(int topicId) => _http.post('/topics/$topicId/skip');

  /// POST /api/v1/topics/{id}/complete。
  /// 可能抛出：409 TOPIC_ALREADY_COMPLETED
  Future<void> complete(int topicId) => _http.post('/topics/$topicId/complete');

  /// 检查主题状态是否允许操作（避免 409 错误）。
  Future<bool> canOperate(int topicId) async {
    final topic = await _http.get('/topics/$topicId');
    if (topic == null) return false;
    final status = (topic['status'] ?? '').toString();
    return status != 'COMPLETED' && status != 'SKIPPED';
  }
}

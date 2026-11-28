import '../core/api/api_client.dart';
import '../core/config.dart';

/// 文件接口（设计文档 §98 - §101 PreSigned URL）。
///
/// 本地存储模式下 uploadUrl 指向 PUT /api/v1/files/local-upload/{fileId}。
class FileApi {
  FileApi._();
  static final FileApi instance = FileApi._();

  final _http = ApiClient.instance;

  /// POST /api/v1/files/upload-url。
  Future<Map<String, dynamic>> createUploadUrl({
    required String fileName,
    required String contentType,
    required int fileSize,
    required String purpose,
  }) async {
    final data = await _http.post('/files/upload-url', {
      'fileName': fileName,
      'contentType': contentType,
      'fileSize': fileSize,
      'purpose': purpose,
    });
    return data is Map<String, dynamic> ? data : const {};
  }

  /// POST /api/v1/files/{fileId}/complete。
  Future<Map<String, dynamic>> complete(String fileId) async {
    final data = await _http.post('/files/$fileId/complete');
    return data is Map<String, dynamic> ? data : const {};
  }

  /// GET /api/v1/files/{fileId}/download-url。
  Future<Map<String, dynamic>> downloadUrl(String fileId) async {
    final data = await _http.get('/files/$fileId/download-url');
    return data is Map<String, dynamic> ? data : const {};
  }

  /// 上传音频字节（本地存储直传 PUT /files/local-upload/{fileId}）。
  Future<void> uploadBytes(String fileId, List<int> bytes) =>
      _http.putBytes('/files/local-upload/$fileId', bytes);

  /// 完整录音上传链路：upload-url -> 直传 -> complete。
  ///
  /// purpose 必须是后端 FilePurpose 枚举值：语音录入用 STORY_AUDIO
  /// （写 RECORDING 会被 FileService.parsePurpose 以 FILE_TYPE_INVALID 拒绝）。
  Future<String> uploadAudio({
    required String fileName,
    required int fileSize,
    required List<int> bytes,
    String purpose = 'STORY_AUDIO',
  }) async {
    return uploadFile(
      fileName: fileName,
      contentType: 'audio/m4a',
      fileSize: fileSize,
      bytes: bytes,
      purpose: purpose,
    );
  }

  /// 通用文件完整上传链路（图片等）：upload-url -> 直传 -> complete。
  ///
  /// 返回 fileId。local 存储走带鉴权的 PUT /files/local-upload/{fileId}，
  /// S3/MinIO 走 PreSigned URL 直传，最后调用 complete 标记可用。
  Future<String> uploadFile({
    required String fileName,
    required String contentType,
    required int fileSize,
    required List<int> bytes,
    String purpose = 'STORY_IMAGE',
  }) async {
    final upload = await createUploadUrl(
      fileName: fileName,
      contentType: contentType,
      fileSize: fileSize,
      purpose: purpose,
    );
    final fileId = upload['fileId']?.toString() ?? '';
    final uploadUrl = upload['uploadUrl']?.toString() ?? '';
    if (fileId.isEmpty) {
      throw Exception('The server did not return a fileId. Response fields=${upload.keys.toList()}');
    }
    if (uploadUrl.isEmpty || uploadUrl.contains('/local-upload/')) {
      // 本地存储：走带鉴权的 PUT /files/local-upload/{fileId}
      await uploadBytes(fileId, bytes);
    } else {
      // S3/MinIO 模式：直传 PreSigned URL
      final uri = Uri.parse(resolveStorageUrl(uploadUrl));
      final res = await ApiClient.instancePut(uri, bytes, contentType);
      if (res >= 400) {
        throw Exception('Upload failed (HTTP $res): $uri');
      }
    }
    await complete(fileId);
    return fileId;
  }

  /// 把服务端下发的存储地址改写成设备真正能访问的地址。
  ///
  /// 后端 app.storage.local.public-base-url 默认是 http://127.0.0.1:8080 —— 这是
  /// “服务端视角”的地址：Android 模拟器里的 127.0.0.1 是模拟器自身，真机上更是完全
  /// 不可达，直传会直接连接失败，而后端日志里一条记录都不会有。因此当地址指向回环
  /// 主机时，改用 AppConfig.baseUrl 的 scheme/host/port（如 10.0.2.2 或局域网 IP）。
  static String resolveStorageUrl(String url) {
    if (url.isEmpty) return url;
    final uri = Uri.parse(url.startsWith('http') ? url : _apiRoot() + url);
    const loopback = {'localhost', '127.0.0.1', '0.0.0.0', '::1', '10.0.2.2'};
    if (!loopback.contains(uri.host.toLowerCase())) return uri.toString();

    final base = Uri.tryParse(AppConfig.baseUrl);
    if (base == null || base.host.isEmpty) return uri.toString();
    if (base.host.toLowerCase() == uri.host.toLowerCase()) return uri.toString();

    return uri
        .replace(scheme: base.scheme, host: base.host, port: base.port)
        .toString();
  }

  static String _apiRoot() {
    final index = AppConfig.baseUrl.indexOf('://');
    final end = AppConfig.baseUrl.indexOf('/', index == -1 ? 0 : index + 3);
    return end == -1 ? AppConfig.baseUrl : AppConfig.baseUrl.substring(0, end);
  }
}


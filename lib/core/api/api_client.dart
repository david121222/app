import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../auth/auth_store.dart';
import '../auth/session_guard.dart';
import 'api_exception.dart';

/// 统一 HTTP 客户端（设计文档 §56 Bearer Token、§57 统一响应结构）。
///
/// 自动注入 Authorization，解析 {code,message,data,requestId} 包裹，
/// code != 0 时抛出 [ApiException]。
/// 会话失效（10007/10008/401）时交给 [SessionGuard] 清登录态并强制回登录页。
class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  final http.Client _http = http.Client();

  Uri _uri(String path, [Map<String, String>? query]) {
    final base = AppConfig.baseUrl.endsWith('/')
        ? AppConfig.baseUrl.substring(0, AppConfig.baseUrl.length - 1)
        : AppConfig.baseUrl;
    return Uri.parse('$base$path').replace(queryParameters: query);
  }

  Map<String, String> _headers() {
    final headers = <String, String>{
      'Content-Type': 'application/json; charset=utf-8',
    };
    final token = AuthStore.instance.accessToken;
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  /// 把底层网络异常（SocketException / ClientException）翻译成可操作的排查提示，
  /// 同时保留原始信息便于定位；网络层错误不再只是一句“网络请求失败”。
  static String _explainNetworkError(Object error) {
    final detail = error.toString();
    final hint = networkErrorHint(detail);
    return hint == null
        ? detail
        : '$detail\n$hint (backend base URL: ${AppConfig.baseUrl})';
  }

  Future<dynamic> _send(
    Future<http.Response> Function() run,
  ) async {
    late final http.Response response;
    try {
      response = await run();
    } catch (e) {
      throw ApiException(-1, 'Network request failed: ${_explainNetworkError(e)}');
    }
    dynamic decoded;
    if (response.body.isEmpty) {
      decoded = null;
    } else {
      try {
        decoded = jsonDecode(utf8.decode(response.bodyBytes));
      } catch (_) {
        decoded = null;
      }
    }
    if (response.statusCode >= 400) {
      final code = decoded is Map<String, dynamic>
          ? ((decoded['code'] as num?)?.toInt() ?? response.statusCode)
          : response.statusCode;
      final message = decoded is Map<String, dynamic>
          ? (decoded['message']?.toString() ?? 'Request failed')
          : 'Request failed (HTTP ${response.statusCode})';
      final error = ApiException(code, message,
          httpStatus: response.statusCode,
          requestId:
              decoded is Map<String, dynamic> ? decoded['requestId']?.toString() : null);
      unawaited(SessionGuard.instance.handle(error));
      throw error;
    }
    if (decoded is Map<String, dynamic>) {
      final code = (decoded['code'] as num?)?.toInt() ?? -1;
      if (code != 0) {
        final error = ApiException(
            code, decoded['message']?.toString() ?? 'Request failed',
            httpStatus: response.statusCode,
            requestId: decoded['requestId']?.toString());
        unawaited(SessionGuard.instance.handle(error));
        throw error;
      }
      return decoded['data'];
    }
    return decoded;
  }

  Future<dynamic> get(String path, [Map<String, String>? query]) => _send(
        () => _http.get(_uri(path, query), headers: _headers()),
      );

  Future<dynamic> post(String path, [Object? body]) => _send(
        () => _http.post(_uri(path), headers: _headers(), body: jsonEncode(body)),
      );

  Future<dynamic> put(String path, [Object? body]) => _send(
        () => _http.put(_uri(path), headers: _headers(), body: jsonEncode(body)),
      );

  Future<dynamic> delete(String path, [Object? body]) => _send(
        () => _http.delete(_uri(path), headers: _headers(), body: jsonEncode(body)),
      );

  /// 直传字节（本地存储模式的直传接口 PUT /files/local-upload/{fileId}）。
  Future<void> putBytes(String path, List<int> bytes) async {
    final http.Response response;
    try {
      response = await _http.put(_uri(path), headers: _headers(), body: bytes);
    } catch (e) {
      throw ApiException(-1, 'Upload failed: ${_explainNetworkError(e)}');
    }
    if (response.statusCode >= 400) {
      // 后端 4xx 会返回 {code,message} 信封，必须解析出来，否则只能看到
      // “上传失败（HTTP 400）”这类无法定位的提示。
      Map<String, dynamic>? body;
      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is Map<String, dynamic>) body = decoded;
      } catch (_) {
        body = null;
      }
      final code = body == null ? response.statusCode : ((body['code'] as num?)?.toInt() ?? response.statusCode);
      final message = body?['message']?.toString() ?? 'Upload failed (HTTP ${response.statusCode})';
      final error = ApiException(code, message, httpStatus: response.statusCode,
          requestId: body?['requestId']?.toString());
      unawaited(SessionGuard.instance.handle(error));
      throw error;
    }
  }

  /// 直传字节到任意 URL（S3/MinIO PreSigned PUT），返回 HTTP 状态码。
  static Future<int> instancePut(Uri uri, List<int> bytes, String contentType) async {
    final response = await instance._http.put(
      uri,
      headers: {'Content-Type': contentType},
      body: bytes,
    );
    return response.statusCode;
  }
}

/// 解析底层网络异常文本，返回可操作的排查建议；无法判断时返回 null。
///
/// 不能只匹配英文消息：Android 用 errno 1/111/110…，Windows 用 Winsock 错误码
/// 1225/10060…，而且消息文本会随系统语言本地化，因此必须优先按错误码判断。
String? networkErrorHint(String detail) {
  final text = detail.toLowerCase();
  final errnoMatch = RegExp(r'errno\s*=\s*(-?\d+)').firstMatch(text);
  final errno = errnoMatch == null ? null : int.tryParse(errnoMatch.group(1)!);

  // Android 缺少 android.permission.INTERNET 时 socket 被系统直接拒绝（EPERM = 1）。
  // 必须用 errno == 1 精确判断：字符串包含会把 Windows 的 errno = 1225 误判成这里。
  if (errno == 1 || text.contains('operation not permitted')) {
    return 'errno = 1 (Operation not permitted) usually means the installed build '
        'is missing android.permission.INTERNET (Android refuses to create a socket). '
        'Declare the permission in android/app/src/main/AndroidManifest.xml, '
        'then rebuild and reinstall (permissions are only applied at install time).';
  }
  if (text.contains('failed host lookup') ||
      errno == 11001 ||
      errno == 11004 ||
      text.contains('name or service not known')) {
    return 'Could not resolve the host: use 10.0.2.2 on an emulator, or the '
        'LAN IP of your dev machine on a real device — never localhost / 127.0.0.1.';
  }
  if (text.contains('cleartext')) {
    return 'Android blocks cleartext HTTP: add this address to '
        'android/app/src/main/res/xml/network_security_config.xml, or use https.';
  }
  // 连接被拒绝：Android errno 111，Windows Winsock 1225 / 10061。
  if (errno == 111 ||
      errno == 1225 ||
      errno == 10061 ||
      text.contains('connection refused')) {
    return 'Connection refused: inside an emulator, localhost is the emulator itself. '
        'Run adb reverse tcp:8080 tcp:8080 (with several devices use '
        'adb -s <serial> reverse ...; re-run after an emulator restart), or start the app '
        'with --dart-define=API_BASE_URL=http://10.0.2.2:8080/api/v1, '
        'and make sure the Spring Boot backend is listening on port 8080.';
  }
  if (errno == 110 || errno == 10060 || text.contains('timed out')) {
    return 'Connection timed out: the address is reachable but the backend did not '
        'answer. Check whether the backend is stuck and whether the firewall allows 8080.';
  }
  if (errno == 101 ||
      errno == 113 ||
      errno == 102 ||
      errno == 10065 ||
      errno == 10051 ||
      text.contains('network is unreachable') ||
      text.contains('no route to host')) {
    return 'The device cannot reach this address: make sure the emulator/device has '
        'network access, that a real device shares the Wi-Fi network with the dev '
        'machine, and that the firewall allows port 8080.';
  }
  return null;
}


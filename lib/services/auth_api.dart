import '../core/api/api_client.dart';
import '../core/auth/auth_store.dart';

/// 认证接口（设计文档 §71 - §74）。
class AuthApi {
  AuthApi._();
  static final AuthApi instance = AuthApi._();

  final _http = ApiClient.instance;

  /// POST /api/v1/auth/send-code，开发环境后端会回显 devCode。
  Future<String?> sendCode({
    required String type,
    required String accountType,
    required String account,
  }) async {
    final data = await _http.post('/auth/send-code', {
      'type': type,
      'accountType': accountType,
      'account': account,
    });
    if (data is Map<String, dynamic>) {
      return data['devCode']?.toString();
    }
    return null;
  }

  /// POST /api/v1/auth/register。
  Future<void> register({
    required String accountType,
    required String account,
    required String code,
    required String password,
  }) async {
    final data = await _http.post('/auth/register', {
      'accountType': accountType,
      'account': account,
      'code': code,
      'password': password,
    });
    await _store(data);
  }

  /// POST /api/v1/auth/login。
  Future<void> login({
    required String accountType,
    required String account,
    required String password,
  }) async {
    final data = await _http.post('/auth/login', {
      'accountType': accountType,
      'account': account,
      'password': password,
    });
    await _store(data);
  }

  /// POST /api/v1/auth/refresh。
  Future<void> refresh() async {
    final rt = AuthStore.instance.refreshToken;
    if (rt == null || rt.isEmpty) return;
    final data = await _http.post('/auth/refresh', {'refreshToken': rt});
    await _store(data);
  }

  /// POST /api/v1/auth/logout。
  Future<void> logout() async {
    try {
      await _http.post('/auth/logout');
    } finally {
      await AuthStore.instance.clear();
    }
  }

  Future<void> _store(dynamic data) async {
    if (data is! Map<String, dynamic>) return;
    final userId = (data['userId'] as num?)?.toInt();
    final access = data['accessToken']?.toString() ?? '';
    final refresh = data['refreshToken']?.toString() ?? '';
    if (access.isNotEmpty) {
      await AuthStore.instance.save(
        userId: userId ?? 0,
        accessToken: access,
        refreshToken: refresh,
      );
    }
  }
}

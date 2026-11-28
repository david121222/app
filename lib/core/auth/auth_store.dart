import 'package:shared_preferences/shared_preferences.dart';

/// Token 本地持久化（设计文档 §56 Authorization: Bearer {accessToken}）。
class AuthStore {
  AuthStore._();
  static final AuthStore instance = AuthStore._();

  static const _kAccess = 'auth.accessToken';
  static const _kRefresh = 'auth.refreshToken';
  static const _kUserId = 'auth.userId';

  String? accessToken;
  String? refreshToken;
  int? userId;

  bool get isLoggedIn => accessToken != null && accessToken!.isNotEmpty;

  Future<void> load() async {
    final sp = await SharedPreferences.getInstance();
    accessToken = sp.getString(_kAccess);
    refreshToken = sp.getString(_kRefresh);
    userId = sp.getInt(_kUserId);
  }

  Future<void> save({
    required int userId,
    required String accessToken,
    required String refreshToken,
  }) async {
    this.userId = userId;
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
    final sp = await SharedPreferences.getInstance();
    await sp.setInt(_kUserId, userId);
    await sp.setString(_kAccess, accessToken);
    await sp.setString(_kRefresh, refreshToken);
  }

  Future<void> clear() async {
    accessToken = null;
    refreshToken = null;
    userId = null;
    final sp = await SharedPreferences.getInstance();
    await sp.remove(_kAccess);
    await sp.remove(_kRefresh);
    await sp.remove(_kUserId);
  }

  static Map<String, dynamic> parseTokens(dynamic data) {
    return data is Map<String, dynamic> ? data : const {};
  }

  static String? asString(dynamic v) => v?.toString();
}

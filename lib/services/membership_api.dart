import '../core/api/api_client.dart';
import '../models/entitlement.dart';

/// 会员接口（设计文档 §11、§16、§80 - §85）。
class MembershipApi {
  MembershipApi._();
  static final MembershipApi instance = MembershipApi._();

  final _http = ApiClient.instance;

  /// GET /api/v1/memberships/plans。
  Future<dynamic> plans() => _http.get('/memberships/plans');

  /// GET /api/v1/memberships/current。
  Future<Map<String, dynamic>> current() async {
    final data = await _http.get('/memberships/current');
    return data is Map<String, dynamic> ? data : const {};
  }

  /// GET /api/v1/memberships/entitlements：Free/Premium 对比 + 本周期用量。
  Future<Entitlements> entitlements() async {
    final data = await _http.get('/memberships/entitlements');
    return data is Map<String, dynamic>
        ? Entitlements.fromJson(data)
        : Entitlements.empty;
  }

  /// POST /api/v1/memberships/cancel。
  Future<void> cancel([String? reason]) =>
      _http.post('/memberships/cancel', {'reason': reason});

  /// POST /api/v1/memberships/resume。
  Future<void> resume() => _http.post('/memberships/resume');
}

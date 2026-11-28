import '../core/api/api_client.dart';
import '../models/payment_channel_option.dart';

/// 支付接口（设计文档 §17 - §21、§114 - §121）。
class PaymentApi {
  PaymentApi._();
  static final PaymentApi instance = PaymentApi._();

  final _http = ApiClient.instance;

  /// POST /api/v1/payment/orders。
  Future<Map<String, dynamic>> createOrder({
    required String planCode,
    String paymentChannel = 'MOCK',
  }) async {
    final data = await _http.post('/payment/orders', {
      'planCode': planCode,
      'paymentChannel': paymentChannel,
    });
    return data is Map<String, dynamic> ? data : const {};
  }

  /// GET /api/v1/payment/channels：后端配置的可用支付渠道（Stripe / Apple / Google / Mock）。
  Future<List<PaymentChannelOption>> channels() async {
    final data = await _http.get('/payment/channels');
    return data is List
        ? data
            .whereType<Map<String, dynamic>>()
            .map(PaymentChannelOption.fromJson)
            .toList(growable: false)
        : const [];
  }

  /// GET /api/v1/payment/orders/{orderNo}（订单查询以数据库真实状态为准，§153）。
  Future<Map<String, dynamic>> getOrder(String orderNo) async {
    final data = await _http.get('/payment/orders/$orderNo');
    return data is Map<String, dynamic> ? data : const {};
  }

  /// POST /api/v1/payment/orders/{orderNo}/verify：上报 IAP purchaseToken。
  ///
  /// Play Billing 购买完成后回传；服务端调 Play Developer API 校验通过即入账开通
  /// （§45：支付事实以第三方校验为准，不信任客户端上报内容本身）。
  Future<Map<String, dynamic>> verifyPurchase({
    required String orderNo,
    required String purchaseToken,
    String? productId,
  }) async {
    final data = await _http.post('/payment/orders/$orderNo/verify', {
      'purchaseToken': purchaseToken,
      if (productId != null && productId.isNotEmpty) 'productId': productId,
    });
    return data is Map<String, dynamic> ? data : const {};
  }

  /// GET /api/v1/payment/orders。
  Future<dynamic> listOrders({int page = 1, int pageSize = 20}) =>
      _http.get('/payment/orders', {'page': '$page', 'pageSize': '$pageSize'});

  /// POST /api/v1/payment/orders/{orderNo}/cancel。
  Future<void> cancelOrder(String orderNo) =>
      _http.post('/payment/orders/$orderNo/cancel');

  /// POST /api/v1/payment/orders/{orderNo}/refund。
  ///
  /// 退款金额由后端按订单与退款规则校验，前端只需传 orderNo；
  /// reason 为用户填写的退款原因（可选），amount 由后端决定不信任客户端。
  Future<Map<String, dynamic>> refund(String orderNo, {String? reason}) async {
    final body = <String, dynamic>{
      if (reason != null && reason.isNotEmpty) 'reason': reason,
    };
    final data = await _http.post('/payment/orders/$orderNo/refund', body);
    return data is Map<String, dynamic> ? data : const {};
  }
}

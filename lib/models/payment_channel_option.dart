/// 支付渠道（GET /api/v1/payment/channels）。
///
/// 后端根据配置决定渠道是否可用：Apple/Google 需要原生 IAP（P1），Stripe 需要密钥。
/// 客户端只渲染 available 的渠道，未开放的显示为“即将上线”而不是让支付失败。
class PaymentChannelOption {
  const PaymentChannelOption({
    required this.code,
    required this.available,
    required this.recommended,
    required this.testMode,
    required this.hostedCheckout,
  });

  final String code;
  final bool available;
  final bool recommended;
  final bool testMode;
  final bool hostedCheckout;

  factory PaymentChannelOption.fromJson(Map<String, dynamic> json) =>
      PaymentChannelOption(
        code: json['code']?.toString() ?? 'MOCK',
        available: json['available'] == true,
        recommended: json['recommended'] == true,
        testMode: json['testMode'] == true,
        hostedCheckout: json['hostedCheckout'] == true,
      );
}

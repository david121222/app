import 'dart:async';
import 'dart:convert';

import 'package:in_app_purchase/in_app_purchase.dart';

import 'payment_api.dart';

/// Google Play Billing 购买结果（UI 侧按枚举选文案，service 不依赖 l10n）。
enum PlayBillingResult {
  /// 购买完成且服务端已校验入账。
  success,

  /// 当前平台/设备不支持，或设备上没有 Google Play 服务。
  unavailable,

  /// 用户在收银台取消。
  cancelled,

  /// 拉起购买失败（商品未配置 / Billing 不可用等），message 带原因。
  failed,

  /// 等待 Play 确认超时（订单可能仍在处理，由轮询/RTDN 兜底）。
  timeout,

  /// 购买成功但服务端校验上报失败（订单仍 PENDING，RTDN 推送可兜底入账）。
  verifyFailed,
}

/// 购买结果 + 可选错误详情。
class PlayBillingOutcome {
  const PlayBillingOutcome(this.result, [this.message]);

  final PlayBillingResult result;
  final String? message;
}

/// Google Play Billing 购买流程封装（in_app_purchase 插件，设计文档 §22 Android）。
///
/// 完整链路：isAvailable -&gt; queryProductDetails -&gt; buyNonConsumable
/// -&gt; purchaseStream 等终态 -&gt; completePurchase（acknowledge，必须）
/// -&gt; 回传 purchaseToken 走服务端校验入账。
class PlayBillingService {
  PlayBillingService._();
  static final PlayBillingService instance = PlayBillingService._();

  /// 等待 Play 收银台终态的上限；pending/deferred 会一直等到这里。
  static const _purchaseTimeout = Duration(seconds: 90);

  /// 从下单响应 payload 解析 Play 商品 ID；坏 JSON / 缺字段返回 null。
  static String? productIdFromPayload(String? payload) {
    if (payload == null || payload.isEmpty) return null;
    try {
      final data = jsonDecode(payload);
      if (data is! Map<String, dynamic>) return null;
      final id = data['productId']?.toString();
      return id == null || id.isEmpty ? null : id;
    } catch (_) {
      return null;
    }
  }

  /// 拉起 Play Billing 购买并回传校验（阻塞到终态、上报完成或超时）。
  Future<PlayBillingOutcome> buyAndVerify({
    required String orderNo,
    required String? payload,
  }) async {
    final productId = productIdFromPayload(payload);
    if (productId == null) {
      // 下单响应缺 productId（后端配置异常），没有可拉起的商品。
      return const PlayBillingOutcome(PlayBillingResult.failed,
          'missing productId in order payload');
    }

    final iap = InAppPurchase.instance;
    bool available = false;
    try {
      available = await iap.isAvailable();
    } catch (_) {
      // Windows/Web/无 Google Play 服务：平台通道缺失（MissingPluginException）。
      return const PlayBillingOutcome(PlayBillingResult.unavailable);
    }
    if (!available) {
      return const PlayBillingOutcome(PlayBillingResult.unavailable);
    }

    // Play 要求用 ProductDetails 对象拉起 billing flow。
    final query = await iap.queryProductDetails({productId});
    print('========================================');
    print('Google Play Billing Product Query');
    print('========================================');
    print('productId: $productId');
    print('error: ${query.error}');
    print('error.code: ${query.error?.code}');
    print('error.message: ${query.error?.message}');
    print('error.details: ${query.error?.details}');
    print('notFoundIDs: ${query.notFoundIDs}');
    print('productDetails.length: ${query.productDetails.length}');

    for (final product in query.productDetails) {
      print('----------------------------------------');
      print('product.id: ${product.id}');
      print('product.title: ${product.title}');
      print('product.description: ${product.description}');
      print('product.price: ${product.price}');
      print('product.rawPrice: ${product.rawPrice}');
      print('product.currencyCode: ${product.currencyCode}');
    }

    print('========================================');
    if (query.error != null) {
      return PlayBillingOutcome(
          PlayBillingResult.failed, query.error!.message);
    }
    if (query.productDetails.isEmpty) {
      return PlayBillingOutcome(PlayBillingResult.failed,
          'product not found in Play Console: $productId');
    }

    final done = Completer<PlayBillingOutcome>();
    void finish(PlayBillingOutcome outcome) {
      if (!done.isCompleted) {
        done.complete(outcome);
      }
    }

    // 先监听再拉起，避免购买事件在监听建立前到达。
    final sub = iap.purchaseStream.listen((purchases) async {
      for (final purchase in purchases) {
        if (purchase.productID != productId || done.isCompleted) continue;
        switch (purchase.status) {
          case PurchaseStatus.pending:
            break; // 继续等待（Play 异步确认）
          case PurchaseStatus.canceled:
            finish(const PlayBillingOutcome(PlayBillingResult.cancelled));
          case PurchaseStatus.error:
            finish(PlayBillingOutcome(PlayBillingResult.failed,
                purchase.error?.message ?? 'purchase error'));
          case PurchaseStatus.purchased:
          case PurchaseStatus.restored:
            try {
              // 必须 acknowledge（completePurchase），否则 3 天后 Play 自动退款。
              await iap.completePurchase(purchase);
            } catch (e) {
              finish(PlayBillingOutcome(
                  PlayBillingResult.failed, 'completePurchase: $e'));
              break;
            }
            try {
              // Android 上 serverVerificationData 即 Play purchaseToken
              //（acknowledge/consume 均以它为 token）。
              await PaymentApi.instance.verifyPurchase(
                orderNo: orderNo,
                purchaseToken: purchase.verificationData.serverVerificationData,
                productId: productId,
              );
              finish(const PlayBillingOutcome(PlayBillingResult.success));
            } catch (e) {
              finish(PlayBillingOutcome(
                  PlayBillingResult.verifyFailed, e.toString()));
            }
        }
      }
    }, onError: (Object e) =>
            finish(PlayBillingOutcome(PlayBillingResult.failed, e.toString())));

    final timer = Timer(_purchaseTimeout, () => finish(
        const PlayBillingOutcome(PlayBillingResult.timeout)));

    try {
      final started = await iap.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: query.productDetails.first),
      );
      if (!started) {
        finish(const PlayBillingOutcome(
            PlayBillingResult.failed, 'buyNonConsumable returned false'));
      }
    } catch (e) {
      finish(PlayBillingOutcome(PlayBillingResult.failed, e.toString()));
    }

    final outcome = await done.future;
    await sub.cancel();
    timer.cancel();
    return outcome;
  }
}
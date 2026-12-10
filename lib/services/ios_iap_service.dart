import 'dart:async';
import 'dart:convert';

import 'package:in_app_purchase/in_app_purchase.dart';

import 'payment_api.dart';

/// iOS StoreKit 购买结果（UI 侧按枚举选文案，service 不依赖 l10n）。
enum IosIapResult {
  /// 购买完成且服务端已校验入账。
  success,

  /// 当前平台/设备不支持，或设备上没有 App Store 支付能力。
  unavailable,

  /// 用户在收银台取消。
  cancelled,

  /// 拉起购买失败（商品未配置 / StoreKit 不可用等），message 带原因。
  failed,

  /// 等待 StoreKit 确认超时（订单可能仍在处理，由轮询/服务端回调兜底）。
  timeout,

  /// 购买成功但服务端校验上报失败（订单仍 PENDING，服务端回调可兜底入账）。
  verifyFailed,
}

/// 购买结果 + 可选错误详情。
class IosIapOutcome {
  const IosIapOutcome(this.result, [this.message]);

  final IosIapResult result;
  final String? message;
}

/// iOS StoreKit 内购购买流程封装（in_app_purchase 插件，§22 iOS）。
///
/// 完整链路：isAvailable -> queryProductDetails -> buyNonConsumable
/// -> purchaseStream 等终态 -> completePurchase（必须）
/// -> 回传 purchaseToken 走服务端校验入账。
class IosIapService {
  IosIapService._();
  static final IosIapService instance = IosIapService._();

  /// 等待 StoreKit 收银台终态的上限；pending/deferred 会一直等到这里。
  static const _purchaseTimeout = Duration(seconds: 90);

  /// 从下单响应 payload 解析 App Store 商品 ID；坏 JSON / 缺字段返回 null。
  static String? productIdFromPayload(String? payload) {
    if (payload == null || payload.isEmpty) return null;
    try {
      final data = jsonDecode(payload) as Map<String, dynamic>?;
      if (data == null) return null;
      final id = data['productId']?.toString();
      return id == null || id.isEmpty ? null : id;
    } catch (_) {
      return null;
    }
  }

  /// 拉起 App Store 购买并回传校验（阻塞到终态、上报完成或超时）。
  Future<IosIapOutcome> buyAndVerify({
    required String orderNo,
    required String? payload,
  }) async {
    final productId = productIdFromPayload(payload);
    if (productId == null) {
      // 下单响应缺 productId（后端配置异常），没有可拉起的商品。
      return const IosIapOutcome(IosIapResult.failed,
          'missing productId in order payload');
    }

    final iap = InAppPurchase.instance;
    bool available = false;
    try {
      available = await iap.isAvailable();
    } catch (_) {
      // 非 iOS 平台或 StoreKit 不可用：平台通道缺失（MissingPluginException）。
      return const IosIapOutcome(IosIapResult.unavailable);
    }
    if (!available) {
      return const IosIapOutcome(IosIapResult.unavailable);
    }

    // StoreKit 要求用 ProductDetails 对象拉起购买 flow。
    final query = await iap.queryProductDetails({productId});
    if (query.error != null) {
      return IosIapOutcome(
          IosIapResult.failed, query.error!.message);
    }
    if (query.productDetails.isEmpty) {
      return IosIapOutcome(IosIapResult.failed,
          'product not found in App Store Connect: $productId');
    }

    final done = Completer<IosIapOutcome>();
    void finish(IosIapOutcome outcome) {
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
            break; // 继续等待（StoreKit 异步确认）
          case PurchaseStatus.canceled:
            finish(const IosIapOutcome(IosIapResult.cancelled));
          case PurchaseStatus.error:
            finish(IosIapOutcome(IosIapResult.failed,
                purchase.error?.message ?? 'purchase error'));
          case PurchaseStatus.purchased:
          case PurchaseStatus.restored:
            try {
              // 必须 completePurchase（finish transaction），否则订单会一直 pending。
              await iap.completePurchase(purchase);
            } catch (e) {
              finish(IosIapOutcome(
                  IosIapResult.failed, 'completePurchase: $e'));
              break;
            }
            try {
              // iOS 上 verificationData 即 App Store 收据数据（base64）。
              await PaymentApi.instance.verifyPurchase(
                orderNo: orderNo,
                purchaseToken: purchase.verificationData.localVerificationData ??
                    purchase.verificationData.serverVerificationData,
                productId: productId,
              );
              finish(const IosIapOutcome(IosIapResult.success));
            } catch (e) {
              finish(IosIapOutcome(
                  IosIapResult.verifyFailed, e.toString()));
            }
        }
      }
    }, onError: (Object e) =>
        finish(IosIapOutcome(IosIapResult.failed, e.toString())));

    final timer = Timer(_purchaseTimeout, () => finish(
        const IosIapOutcome(IosIapResult.timeout)));

    try {
      final started = await iap.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: query.productDetails.first),
      );
      if (!started) {
        finish(const IosIapOutcome(
            IosIapResult.failed, 'buyNonConsumable returned false'));
      }
    } catch (e) {
      finish(IosIapOutcome(IosIapResult.failed, e.toString()));
    }

    final outcome = await done.future;
    await sub.cancel();
    timer.cancel();
    return outcome;
  }
}

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../models/entitlement.dart';
import '../../models/payment_channel_option.dart';
import '../../services/membership_api.dart';
import '../../services/payment_api.dart';
import '../../services/play_billing_service.dart';
import '../../services/ios_iap_service.dart';
import '../../widgets/benefit_widgets.dart';
import 'benefits_page.dart';

/// 套餐 + 下单页（GET /memberships/plans、GET /payment/channels、POST /payment/orders）。
///
/// 与旧版差别：把 Free / Premium 的差异直接摊在下单页（对比表 + 解锁清单），
/// 并按后端 /payment/channels 的可用性渲染渠道（Stripe 托管收银台、Apple/Google IAP
/// 未接入时禁用而不是报错），价格与渠道都由后端决定（设计文档 §45）。
class PlansPage extends StatefulWidget {
  const PlansPage({super.key});

  @override
  State<PlansPage> createState() => _PlansPageState();
}

class _PlansPageState extends State<PlansPage> {
  List<Map<String, dynamic>> _plans = const [];
  Entitlements _entitlements = Entitlements.empty;
  List<PaymentChannelOption> _channels = const [];
  String? _channel;
  bool _loading = true;
  bool _paying = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      // 三个接口互不依赖，并发拉取减少首屏时间。
      final plansFuture = MembershipApi.instance.plans();
      final entitlementsFuture = MembershipApi.instance.entitlements();
      final channelsFuture = PaymentApi.instance.channels();
      final plans = await plansFuture;
      final entitlements = await entitlementsFuture;
      final channels = await channelsFuture;
      if (!mounted) return;
      // iOS: 仅保留 Apple IAP 渠道，移除 Stripe/PayPal/MOCK 等外部支付渠道，
      // 遵循 App Store 审核指南 3.1.1（数字商品必须使用 App 内购买）。
      final iosChannels = Platform.isIOS
          ? channels.where((c) => c.code.toUpperCase() == 'APPLE_IAP' || c.code.toUpperCase() == 'APPLE').toList(growable: false)
          : channels;
      setState(() {
        _plans = plans is List
            ? plans.whereType<Map<String, dynamic>>().toList(growable: false)
            : const [];
        _entitlements = entitlements;
        _channels = iosChannels;
        _channel ??= _defaultChannel(iosChannels);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  /// 默认渠道：iOS 上优先选择 Apple IAP；其余平台按后端 recommended 可用渠道选择。
  String? _defaultChannel(List<PaymentChannelOption> channels) {
    if (Platform.isIOS) {
      for (final c in channels) {
        if (c.available && (c.code.toUpperCase() == 'APPLE_IAP' || c.code.toUpperCase() == 'APPLE')) return c.code;
      }
      for (final c in channels) {
        if (c.available && (c.code.toUpperCase() == 'APPLE_IAP' || c.code.toUpperCase() == 'APPLE')) return c.code;
      }
    }
    for (final c in channels) {
      if (c.available && c.recommended) return c.code;
    }
    for (final c in channels) {
      if (c.available) return c.code;
    }
    return channels.isEmpty ? 'MOCK' : null;
  }

  Map<String, dynamic>? get _paidPlan {
    for (final plan in _plans) {
      if (!_isFreeCode(plan['planCode']?.toString())) return plan;
    }
    return _plans.isEmpty ? null : _plans.first;
  }

  bool _isFreeCode(String? code) =>
      code == null || code.isEmpty || code.toUpperCase() == 'FREE';

  Future<void> _buy(Map<String, dynamic> plan) async {
    final l = AppLocalizations.of(context);
    final channel = _channel ?? 'MOCK';
    setState(() {
      _paying = true;
      _error = null;
    });
    try {
      final order = await PaymentApi.instance.createOrder(
        planCode: plan['planCode']?.toString() ?? '',
        paymentChannel: channel,
      );
      final orderNo = order['orderNo']?.toString() ?? '';
      final paymentUrl = order['paymentUrl']?.toString() ?? '';
      // iOS：使用 StoreKit 内购（App Store 购买 -> completePurchase -> 上报收据入账）。
      if (Platform.isIOS && mounted) {
        await _buyViaIosIap(orderNo, order['payload']?.toString(), l);
        return;
      }
      // Stripe 等托管收银台：先把用户带到外部支付页，再轮询订单状态（§114 - §121）。
      if (paymentUrl.isNotEmpty && mounted) {
        await _showCheckoutDialog(channel, paymentUrl);
      } else if (channel == 'GOOGLE' && mounted) {
        // Google Play Billing：真实拉起内购 -> completePurchase -> 上报 purchaseToken 入账。
        await _buyViaPlayBilling(orderNo, order['payload']?.toString(), l);
        return;
      } else if (mounted) {
        // 其余无网页收银台的渠道（Apple IAP 客户端暂未接）：直接说明原因，
        // 不再静默轮询 15 秒后报「支付仍在处理中」（用户反馈「点了没跳转、像没反应」）。
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(l.plansIapNativeHint(channelLabel(l, channel))),
        ));
        return;
      }
      final latest = await _waitForPaid(orderNo, order);
      if (!mounted) return;
      final paid = latest['status']?.toString() == 'PAID';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        backgroundColor: paid ? Colors.green : null,
        content: Text(paid
            ? l.plansPaymentSuccess
            : l.plansPaymentPending(latest['status']?.toString() ?? '-')),
      ));
      await _load();
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _paying = false);
    }
  }

  /// Google Play Billing 分支：拉起内购 -> completePurchase -> 上报 purchaseToken，
  /// 成功（或校验待 RTDN 兜底）后轮询订单真实状态（§153）。
  Future<void> _buyViaPlayBilling(
      String orderNo, String? payload, AppLocalizations l) async {
    final outcome = await PlayBillingService.instance
        .buyAndVerify(orderNo: orderNo, payload: payload);
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    switch (outcome.result) {
      case PlayBillingResult.unavailable:
        messenger.showSnackBar(SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(l.plansPlayUnavailable)));
        return;
      case PlayBillingResult.cancelled:
        messenger.showSnackBar(SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(l.plansPurchaseCancelled)));
        return;
      case PlayBillingResult.failed:
        messenger.showSnackBar(SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(l.plansPurchaseFailed(outcome.message ?? '-'))));
        return;
      case PlayBillingResult.timeout:
        messenger.showSnackBar(SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(l.plansPurchaseTimeout)));
        return;
      case PlayBillingResult.verifyFailed:
        // 购买已成功但上报失败：提示后仍轮询——RTDN 推送可兜底入账。
        messenger.showSnackBar(SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(l.plansPurchaseVerifyFailed)));
        break;
      case PlayBillingResult.success:
        break;
    }
    final latest = await _waitForPaid(orderNo, {'status': 'PENDING'});
    if (!mounted) return;
    final paid = latest['status']?.toString() == 'PAID';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      backgroundColor: paid ? Colors.green : null,
      content: Text(paid
          ? l.plansPaymentSuccess
          : l.plansPaymentPending(latest['status']?.toString() ?? '-')),
    ));
    await _load();
  }

  /// iOS StoreKit 分支：拉起内购 -> completePurchase -> 上报收据入账，
  /// 成功（或校验待服务端回调兜底）后轮询订单真实状态（§153）。
  Future<void> _buyViaIosIap(
      String orderNo, String? payload, AppLocalizations l) async {
    final outcome = await IosIapService.instance
        .buyAndVerify(orderNo: orderNo, payload: payload);
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    switch (outcome.result) {
      case IosIapResult.unavailable:
        messenger.showSnackBar(SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(l.plansIosUnavailable)));
        return;
      case IosIapResult.cancelled:
        messenger.showSnackBar(SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(l.plansIosPurchaseCancelled)));
        return;
      case IosIapResult.failed:
        messenger.showSnackBar(SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(l.plansIosPurchaseFailed(outcome.message ?? '-'))));
        return;
      case IosIapResult.timeout:
        messenger.showSnackBar(SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(l.plansIosPurchaseTimeout)));
        return;
      case IosIapResult.verifyFailed:
        // 购买已成功但上报失败：提示后仍轮询——服务端回调可兜底入账。
        messenger.showSnackBar(SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(l.plansIosPurchaseVerifyFailed)));
        break;
      case IosIapResult.success:
        break;
    }
    final latest = await _waitForPaid(orderNo, {'status': 'PENDING'});
    if (!mounted) return;
    final paid = latest['status']?.toString() == 'PAID';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      backgroundColor: paid ? Colors.green : null,
      content: Text(paid
          ? l.plansPaymentSuccess
          : l.plansPaymentPending(latest['status']?.toString() ?? '-')),
    ));
    await _load();
  }

  /// 轮询订单状态：订单以数据库为准（§153），最多等待 15 秒。
  Future<Map<String, dynamic>> _waitForPaid(
      String orderNo, Map<String, dynamic> first) async {
    var latest = first;
    if (orderNo.isEmpty || latest['status']?.toString() == 'PAID') return latest;
    for (var i = 0; i < 15; i++) {
      await Future.delayed(const Duration(seconds: 1));
      latest = await PaymentApi.instance.getOrder(orderNo);
      if (latest['status']?.toString() == 'PAID') break;
    }
    return latest;
  }

  Future<void> _showCheckoutDialog(String channel, String url) async {
    final l = AppLocalizations.of(context);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.plansCheckoutTitle),
        content: SelectableText(
            l.plansCheckoutHint(channelLabel(l, channel), url)),
        actions: [
          TextButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: url));
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            },
            icon: const Icon(Icons.copy, size: 18),
            label: Text(l.actionCopy),
          ),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l.actionConfirm)),
        ],
      ),
    );
  }

  Future<void> _openBenefits() async {
    await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => const BenefitsPage()));
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.plansTitle),
        actions: [
          IconButton(
              tooltip: l.benefitsTitle,
              onPressed: _openBenefits,
              icon: const Icon(Icons.rule_folder_outlined)),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(padding: const EdgeInsets.all(16), children: [
              Text(l.plansTitle,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(l.plansSubtitle,
                  style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 16),
              _currentBanner(context, l),
              const SizedBox(height: 16),
              if (_paidPlan != null) _premiumCard(context, l, _paidPlan!),
              const SizedBox(height: 12),
              _freeCard(context, l),
              const SizedBox(height: 16),
              Text(l.benefitsComparisonTitle,
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: PlanComparisonTable(entitlements: _entitlements),
                ),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    l.plansOrderFailed(_error!),
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ),
              const SizedBox(height: 24),
            ]),
    );
  }
  Widget _currentBanner(BuildContext context, AppLocalizations l) {
    final premium = _entitlements.premium;
    return Card(
      color: premium
          ? const Color(0xFFFFF7E0)
          : Colors.grey.withValues(alpha: 0.12),
      child: ListTile(
        leading: Icon(premium ? Icons.workspace_premium : Icons.person_outline,
            color: premium ? Colors.amber.shade900 : null),
        title: Text(premium
            ? l.planPremiumName
            : '${l.plansStayFree} · ${l.plansFreePriceLabel}'),
        subtitle: Text(premium
            ? l.planDaysRemaining(_entitlements.daysRemaining)
            : l.benefitsLockedCount(_entitlements.lockedCount)),
        trailing: TextButton(
            onPressed: _openBenefits, child: Text(l.actionViewBenefits)),
      ),
    );
  }

  Widget _premiumCard(BuildContext context, AppLocalizations l,
      Map<String, dynamic> plan) {
    final theme = Theme.of(context);
    final price = '${plan['price'] ?? ''} ${plan['currency'] ?? ''}'.trim();
    final unlock = _entitlements.items
        .where((i) => i.premiumValue != i.freeValue)
        .toList(growable: false);
    return Card(
      color: const Color(0xFFFFF7E0),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const PremiumChip(),
            const Spacer(),
            Text(l.plansPricePerMonth(price),
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 8),
          Text(l.plansWhatYouUnlock,
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          if (unlock.isEmpty)
            Text(l.benefitsLockedCount(0))
          else
            for (final item in unlock)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(Icons.check_circle,
                      size: 18, color: Colors.amber.shade900),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${item.nameLabel(l)} · ${item.premiumLabel(l)}',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ]),
              ),
          const SizedBox(height: 12),
          _channelSelector(l),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _paying || _channel == null ? null : () => _buy(plan),
              icon: _paying
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.lock_open),
              label: Text(_paying
                  ? l.plansWaitingPayment
                  : l.plansPayNow(price)),
            ),
          ),
          const SizedBox(height: 8),
          Text(l.plansBillingNote, style: theme.textTheme.bodySmall),
          if (_channel != null)
            Text(l.plansSecureNote(channelLabel(l, _channel!)),
                style: theme.textTheme.bodySmall),
        ]),
      ),
    );
  }


  /// 支付渠道：只允许选择后端返回 available 的渠道（Apple/Google IAP 未接入时置灰）。
  Widget _channelSelector(AppLocalizations l) {
    if (_channels.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(l.plansPaymentMethods,
          style: theme.textTheme.titleSmall
              ?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 4),
      RadioGroup<String>(
        groupValue: _channel,
        onChanged: (v) => setState(() => _channel = v),
        child: Column(
          children: [
            for (final channel in _channels)
              RadioListTile<String>(
                dense: true,
                contentPadding: EdgeInsets.zero,
                value: channel.code,
                enabled: channel.available,
                title: Text(
                  channel.available
                      ? channelLabel(l, channel.code)
                      : '${channelLabel(l, channel.code)} · ${l.plansChannelUnavailable}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                      color: channel.available ? null : theme.disabledColor),
                ),
                subtitle: channel.testMode
                    ? Text(l.plansChannelMock, style: theme.textTheme.bodySmall)
                    : null,
              ),
          ],
        ),
      ),
    ]);
  }

  Widget _freeCard(BuildContext context, AppLocalizations l) {
    final theme = Theme.of(context);
    final included = _entitlements.items
        .where((i) => i.freeValue.toLowerCase() != 'false')
        .toList(growable: false);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(l.plansFreeCardTitle,
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const Spacer(),
            Text(l.plansFreePriceLabel, style: theme.textTheme.bodySmall),
          ]),
          const SizedBox(height: 6),
          if (included.isEmpty) Text(l.benefitsNotIncluded),
          for (final item in included)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(children: [
                const Icon(Icons.check, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('${item.nameLabel(l)} · ${item.freeLabel(l)}',
                      style: theme.textTheme.bodyMedium),
                ),
              ]),
            ),
          const SizedBox(height: 8),
          Text(l.benefitsLockedCount(_entitlements.lockedCount),
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: Colors.amber.shade900)),
        ]),
      ),
    );
  }
}

/// 渠道编码 -> 本地化名称（后端只下发编码，避免中文渠道名出现在英文界面）。
String channelLabel(AppLocalizations l, String code) {
  switch (code.toUpperCase()) {
    case 'STRIPE':
      return l.plansChannelStripe;
    case 'APPLE_IAP':
    case 'APPLE':
      return l.plansChannelApple;
    case 'GOOGLE_PLAY':
    case 'GOOGLE':
      return l.plansChannelGoogle;
    case 'PAYPAL':
      return l.plansChannelPayPal;
    default:
      return l.plansChannelMock;
  }
}


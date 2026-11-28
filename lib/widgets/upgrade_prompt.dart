import 'package:flutter/material.dart';

import '../core/api/api_exception.dart';
import '../l10n/gen/app_localizations.dart';
import '../models/entitlement.dart';
import '../ui/membership/plans_page.dart';
import 'benefit_widgets.dart';

/// 升级引导：把「被拦住了」翻译成「升级后能得到什么」。
///
/// 后端权益错误码（设计文档 §57）：
/// 20003 会员过期 / 20004 无该权益 / 20005 额度用尽 / 60000 需要会员 / 70006 无导出权益。
class BenefitGuard {
  BenefitGuard._();

  static const _blockedCodes = {20003, 20004, 20005, 60000, 70006};

  static bool isBenefitError(Object error) =>
      error is ApiException && _blockedCodes.contains(error.code);

  /// 如果 error 是权益拦截，弹出对比式升级弹窗并返回 true（调用方不再显示原始错误）。
  static Future<bool> handle(BuildContext context, Object error,
      {Entitlements? entitlements, String? benefitCode}) async {
    if (!isBenefitError(error)) return false;
    if (!context.mounted) return true;
    final l = AppLocalizations.of(context);
    final item = benefitCode == null ? null : entitlements?.byCode(benefitCode);
    final name = benefitCode == null ? null : benefitLabel(l, benefitCode);
    final quotaExceeded = error is ApiException && error.code == 20005;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => UpgradeDialog(
        title: quotaExceeded && name != null
            ? l.quotaExceededTitle(name)
            : name == null
                ? l.upgradeCardTitle
                : l.upgradeDialogTitle(name),
        body: _body(l, error, item, name, quotaExceeded),
        entitlements: entitlements,
      ),
    );
    return true;
  }

  static String _body(AppLocalizations l, Object error, EntitlementItem? item,
      String? name, bool quotaExceeded) {
    if (quotaExceeded && item != null && name != null) {
      return item.unlimited
          ? l.quotaExceededBodyUnlimited('${item.used ?? 0}', name)
          : l.quotaExceededBody(
              '${item.remaining ?? 0}/${item.limit ?? 0}',
              item.isDaily ? l.quotaPerDay : l.quotaPerMonth);
    }
    if (name != null) return l.upgradeDialogBody(name);
    return l.upgradeCardBody;
  }
}

/// 权益拦截弹窗：说明 + Free/Premium 对比 + 升级按钮。
class UpgradeDialog extends StatelessWidget {
  const UpgradeDialog({
    super.key,
    required this.title,
    required this.body,
    this.entitlements,
  });

  final String title;
  final String body;
  final Entitlements? entitlements;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final data = entitlements;
    return AlertDialog(
      icon: const Icon(Icons.workspace_premium, color: Colors.amber),
      title: Text(title),
      content: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(body),
          if (data != null && data.items.isNotEmpty) ...[
            const SizedBox(height: 12),
            PlanComparisonTable(entitlements: data),
          ],
        ]),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context), child: Text(l.actionClose)),
        FilledButton.icon(
          onPressed: () {
            Navigator.pop(context);
            openPlans(context);
          },
          icon: const Icon(Icons.arrow_upward, size: 18),
          label: Text(l.actionUpgrade),
        ),
      ],
    );
  }
}

Future<void> openPlans(BuildContext context) => Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const PlansPage()),
    );

/// 常驻升级卡片（首页 / 我的页 / 权益页复用）。
class UpgradeCtaCard extends StatelessWidget {
  const UpgradeCtaCard({
    super.key,
    required this.entitlements,
    this.compact = false,
    this.onUpgrade,
  });

  final Entitlements entitlements;
  final bool compact;

  /// 自定义升级入口（默认直接跳转套餐页）；传入后由调用方负责返回后刷新。
  final VoidCallback? onUpgrade;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (entitlements.premium) return const SizedBox.shrink();
    final price = entitlements.upgradePrice;
    void go() => onUpgrade == null ? openPlans(context) : onUpgrade!();
    return Card(
      color: const Color(0xFFFFF7E0),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(Icons.workspace_premium, color: Colors.amber.shade900),
            const SizedBox(width: 8),
            Expanded(
              child: Text(l.upgradeCardTitle,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700)),
            ),
            if (price != null) const PremiumChip(),
          ]),
          const SizedBox(height: 8),
          Text(l.upgradeCardBody, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 8),
          Text(l.benefitsLockedCount(entitlements.lockedCount),
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: Colors.amber.shade900)),
          const SizedBox(height: 12),
          Row(children: [
            if (price != null)
              Text(
                l.upgradePricePerMonth(
                    '$price ${entitlements.upgradeCurrency ?? ''}'.trim()),
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            const Spacer(),
            FilledButton(
              onPressed: go,
              child: Text(compact ? l.actionSeePlans : l.actionUpgrade),
            ),
          ]),
        ]),
      ),
    );
  }
}

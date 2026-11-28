import 'package:flutter/material.dart';

import '../l10n/gen/app_localizations.dart';
import '../models/entitlement.dart';

/// 会员权益相关的可复用控件。
///
/// 目标：免费用户在任何用到受限功能的地方都能立刻看到「我现在是多少 / 会员是多少」，
/// 而不是等到下单页才知道会员到底多了什么。
class PremiumChip extends StatelessWidget {
  const PremiumChip({super.key, this.label});

  final String? label;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.amber.shade100,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.amber.shade700),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.workspace_premium, size: 14, color: Colors.amber.shade900),
        const SizedBox(width: 4),
        Text(label ?? l.planPremiumChip,
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Colors.amber.shade900)),
      ]),
    );
  }
}

/// 单个权益的用量条：名称 + 已用/上限 + 剩余提示，用完时给出升级入口。
class QuotaTile extends StatelessWidget {
  const QuotaTile({
    super.key,
    required this.item,
    this.onUpgrade,
  });

  final EntitlementItem item;
  final VoidCallback? onUpgrade;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ratio = item.ratio;
    final exhausted = item.exhausted;
    final barColor = item.unlimited
        ? Colors.green
        : exhausted
            ? theme.colorScheme.error
            : ratio != null && ratio >= 0.8
                ? Colors.orange
                : theme.colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(_iconOf(item.code), size: 18, color: barColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(item.nameLabel(l),
                style: theme.textTheme.bodyLarge
                    ?.copyWith(fontWeight: FontWeight.w600)),
          ),
          if (item.unlimited)
            Text(l.benefitsUnlimited,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: Colors.green.shade800))
          else if (item.limit != null)
            Text(item.usedLabel(),
                style: theme.textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600, color: barColor)),
        ]),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: item.unlimited ? 1 : (ratio ?? 0),
            minHeight: 6,
            color: barColor,
            backgroundColor: barColor.withValues(alpha: 0.15),
          ),
        ),
        const SizedBox(height: 6),
        Row(children: [
          Expanded(
            child: Text(
              item.unlimited
                  ? l.quotaUnlimitedUsed(item.used ?? 0)
                  : item.isStorage
                      ? l.quotaRemainingStorage(item.remaining ?? 0)
                      : l.quotaRemaining(item.remaining ?? 0),
              style: theme.textTheme.bodySmall?.copyWith(
                  color: exhausted ? theme.colorScheme.error : null),
            ),
          ),
          if ((exhausted || item.locked) && onUpgrade != null)
            TextButton.icon(
              onPressed: onUpgrade,
              icon: const Icon(Icons.arrow_upward, size: 16),
              label: Text(l.actionUpgrade),
            ),
        ]),
      ]),
    );
  }
}

IconData _iconOf(String code) {
  switch (code) {
    case 'TOPIC_DAILY':
      return Icons.help_outline;
    case 'STORY_MONTHLY':
      return Icons.auto_stories_outlined;
    case 'AUDIO_STORAGE':
      return Icons.mic_none;
    case 'PDF_EXPORT':
    case 'EPUB_EXPORT':
      return Icons.file_download_outlined;
    default:
      return Icons.auto_awesome_outlined;
  }
}

/// Free vs Premium 对比表：把差异摊开在用户面前（含锁定项高亮）。
class PlanComparisonTable extends StatelessWidget {
  const PlanComparisonTable({super.key, required this.entitlements});

  final Entitlements entitlements;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _headerRow(context, l),
        const Divider(height: 1),
        for (final item in entitlements.items) _row(context, l, item),
        const SizedBox(height: 8),
        Text(l.benefitsComparisonCaption,
            style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  Widget _headerRow(BuildContext context, AppLocalizations l) {
    final theme = Theme.of(context);
    final bold = theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        Expanded(flex: 5, child: Text(l.benefitsComparisonTitle, style: bold)),
        Expanded(
            flex: 3,
            child: Text(l.planFreeName, textAlign: TextAlign.end, style: bold)),
        Expanded(
          flex: 3,
          child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            Text(l.planPremiumChip,
                style: bold?.copyWith(color: Colors.amber.shade900)),
            const SizedBox(width: 2),
            Icon(Icons.workspace_premium, size: 14, color: Colors.amber.shade900),
          ]),
        ),
      ]),
    );
  }

  Widget _row(BuildContext context, AppLocalizations l, EntitlementItem item) {
    final theme = Theme.of(context);
    final off = theme.disabledColor;
    final freeOff = item.freeValue.toLowerCase() == 'false';
    final premiumOff = item.premiumValue.toLowerCase() == 'false';
    return Container(
      color: item.locked ? Colors.amber.withValues(alpha: 0.07) : null,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
      child: Row(children: [
        Expanded(
          flex: 5,
          child: Row(children: [
            Icon(
              item.locked ? Icons.lock_outline : Icons.check_circle_outline,
              size: 16,
              color: item.locked ? theme.colorScheme.error : Colors.green.shade700,
            ),
            const SizedBox(width: 6),
            Expanded(child: Text(item.nameLabel(l), style: theme.textTheme.bodyMedium)),
          ]),
        ),
        Expanded(
          flex: 3,
          child: Text(item.freeLabel(l),
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                  color: freeOff
                      ? off
                      : (entitlements.premium ? off : theme.colorScheme.onSurface),
                  fontWeight: entitlements.premium ? FontWeight.normal : FontWeight.w600)),
        ),
        Expanded(
          flex: 3,
          child: Text(item.premiumLabel(l),
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                  color: premiumOff ? off : Colors.amber.shade900,
                  fontWeight: FontWeight.w600)),
        ),
      ]),
    );
  }
}

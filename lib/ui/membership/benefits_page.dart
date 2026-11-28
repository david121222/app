import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../models/entitlement.dart';
import '../../services/membership_api.dart';
import '../../widgets/benefit_widgets.dart';
import '../../widgets/upgrade_prompt.dart';

/// 套餐与权益页（GET /api/v1/memberships/entitlements）。
///
/// 存在的意义：免费用户能一眼看到「我现在这项还剩多少 / 会员这项是多少」，
/// 而不是等到被拦截或到了下单页才知道会员到底多了什么。
class BenefitsPage extends StatefulWidget {
  const BenefitsPage({super.key});

  @override
  State<BenefitsPage> createState() => _BenefitsPageState();
}

class _BenefitsPageState extends State<BenefitsPage> {
  Entitlements _data = Entitlements.empty;
  bool _loading = true;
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
      final data = await MembershipApi.instance.entitlements();
      if (!mounted) return;
      setState(() {
        _data = data;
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

  Future<void> _openPlans() async {
    await openPlans(context);
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.benefitsTitle),
        actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh))],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(_error!, textAlign: TextAlign.center),
                    ),
                    FilledButton(onPressed: _load, child: Text(l.actionRetry)),
                  ]),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(padding: const EdgeInsets.all(16), children: [
                    _planHeader(context),
                    const SizedBox(height: 16),
                    if (!_data.premium) ...[
                      UpgradeCtaCard(entitlements: _data, onUpgrade: _openPlans),
                      const SizedBox(height: 16),
                    ],
                    if (_data.metered.isNotEmpty) ...[
                      Text(l.benefitsUsageTitle,
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          child: Column(children: [
                            for (final item in _data.metered)
                              QuotaTile(
                                  item: item,
                                  onUpgrade: _data.premium ? null : _openPlans),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(_resetHint(),
                                  style: Theme.of(context).textTheme.bodySmall),
                            ),
                          ]),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    Text(l.benefitsComparisonTitle,
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        child: PlanComparisonTable(entitlements: _data),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_data.premium)
                      Text(l.benefitsLockedCount(_data.lockedCount),
                          style: Theme.of(context).textTheme.bodyMedium)
                    else
                      FilledButton.icon(
                        onPressed: _openPlans,
                        icon: const Icon(Icons.arrow_upward),
                        label: Text(l.actionUpgrade),
                      ),
                    const SizedBox(height: 24),
                  ]),
                ),
    );
  }

  Widget _planHeader(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      color: _data.premium ? const Color(0xFFFFF7E0) : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(
              _data.premium ? Icons.workspace_premium : Icons.person_outline,
              color: _data.premium ? Colors.amber.shade900 : null,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _data.premium ? l.planPremiumName : l.planFreeName,
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            if (_data.premium) const PremiumChip(),
          ]),
          const SizedBox(height: 6),
          Text(
            _data.premium
                ? '${l.planCurrentPlan} · ${l.planDaysRemaining(_data.daysRemaining)}'
                : '${l.planCurrentPlan} · ${l.plansFreePriceLabel}',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          Text(l.benefitsIntro, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 6),
          Text(
            l.benefitsLockedCount(_data.lockedCount),
            style: theme.textTheme.bodySmall
                ?.copyWith(color: _data.premium ? null : Colors.amber.shade900),
          ),
        ]),
      ),
    );
  }

  /// 额度说明：按当前展示的计量项决定要提示哪几句（日 / 月 / 存储容量）。
  String _resetHint() {
    final l = AppLocalizations.of(context);
    final parts = <String>[];
    if (_data.metered.any((i) => i.isDaily)) {
      parts.add(l.benefitsQuotaHintDaily);
    }
    if (_data.metered.any((i) => i.isPeriodic && !i.isDaily)) {
      parts.add(l.benefitsQuotaHintMonthly);
    }
    if (_data.metered.any((i) => i.isStorage)) {
      parts.add(l.benefitsStorageHint);
    }
    return parts.isEmpty ? l.benefitsUsageTitle : parts.join(' ');
  }
}


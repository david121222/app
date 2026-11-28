import 'package:flutter/material.dart';

import '../l10n/gen/app_localizations.dart';
import '../models/entitlement.dart';
import '../services/home_api.dart';
import '../services/membership_api.dart';
import '../widgets/benefit_widgets.dart';
import '../widgets/upgrade_prompt.dart';
import 'membership/benefits_page.dart';
import 'topic/today_topic_page.dart';

/// 首页（GET /api/v1/home + GET /api/v1/memberships/entitlements）。
///
/// 免费/付费的差别在首屏就能看到：今日提问的用量条、剩余次数、
/// 以及一个常驻的升级卡片（会员登录后自动隐藏）。
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Map<String, dynamic>? _data;
  Entitlements _entitlements = Entitlements.empty;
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
      final homeFuture = HomeApi.instance.home();
      // 权益接口失败不应阻塞首页：拿不到就退化成“只显示今日提问”。
      final entitlementsFuture = MembershipApi.instance
          .entitlements()
          .catchError((_) => Entitlements.empty);
      final data = await homeFuture;
      final entitlements = await entitlementsFuture;
      if (!mounted) return;
      setState(() {
        _data = data;
        _entitlements = entitlements;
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

  Future<void> _openBenefits() async {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const BenefitsPage()));
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.appTitle), actions: [
        IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
      ]),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(_error!, textAlign: TextAlign.center),
                        ),
                        FilledButton(
                            onPressed: _load, child: Text(l.actionRetry)),
                      ]),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _topicCard(context),
                      const SizedBox(height: 16),
                      if (!_entitlements.premium) ...[
                        UpgradeCtaCard(entitlements: _entitlements),
                        const SizedBox(height: 16),
                      ],
                      if (_entitlements.metered.isNotEmpty) ...[
                        _usageCard(context),
                        const SizedBox(height: 16),
                      ],
                      _statisticsCard(context),
                      const SizedBox(height: 16),
                      _recentStories(context),
                    ],
                  ),
                ),
    );
  }

  Widget _topicCard(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final topic = _data?['todayTopic'] as Map<String, dynamic>?;
    final quota = _entitlements.byCode('TOPIC_DAILY');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.wb_sunny_outlined, size: 20),
            const SizedBox(width: 6),
            Text(l.homeTodayTitle, style: theme.textTheme.titleMedium),
            const Spacer(),
            if (topic != null && topic['completed'] == true)
              Chip(
                  label: Text(l.homeTodayCompleted),
                  visualDensity: VisualDensity.compact),
            if (!_entitlements.premium) const PremiumChip(),
          ]),
          const SizedBox(height: 12),
          if (topic == null)
            Text(l.homeNoToday)
          else ...[
            Text(topic['title']?.toString() ?? '',
                style: theme.textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(topic['question']?.toString() ?? '',
                style: theme.textTheme.bodyMedium),
          ],
          // 免费/付费最直接的差别：今天还能问几次。
          if (quota != null && quota.limit != null) ...[
            const SizedBox(height: 10),
            QuotaTile(item: quota, onUpgrade: _openBenefits),
          ] else if (quota != null && quota.unlimited) ...[
            const SizedBox(height: 10),
            Row(children: [
              Icon(Icons.check_circle_outline,
                  size: 16, color: Colors.green.shade700),
              const SizedBox(width: 6),
              Expanded(
                  child: Text('${l.benefitTopicDaily} · ${l.benefitsUnlimited}',
                      style: theme.textTheme.bodySmall)),
            ]),
          ],
          const SizedBox(height: 12),
          FilledButton.tonal(
            onPressed: () async {
              await Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const TodayTopicPage()));
              _load();
            },
            child: Text(topic == null ? l.homeTodayTitle : l.homeAnswer),
          ),
        ]),
      ),
    );
  }

  /// 本周期用量（每月整理次数等），免费用户在这里看到“还能用几次”。
  Widget _usageCard(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 8),
          Text(l.benefitsUsageTitle, style: Theme.of(context).textTheme.titleMedium),
          for (final item in _entitlements.metered)
            if (item.code != 'TOPIC_DAILY')
              QuotaTile(item: item, onUpgrade: _openBenefits),
          Row(children: [
            Expanded(
              child: Text(l.benefitsLockedCount(_entitlements.lockedCount),
                  style: Theme.of(context).textTheme.bodySmall),
            ),
            TextButton(
                onPressed: _openBenefits, child: Text(l.actionViewBenefits)),
          ]),
        ]),
      ),
    );
  }

  Widget _statisticsCard(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = _data?['statistics'] as Map<String, dynamic>?;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _stat(context, '${s?['storyCount'] ?? 0}', l.homeStatsStories),
            _stat(context, '${s?['chapterCount'] ?? 0}', l.homeStatsChapters),
            _stat(context, '${s?['progress'] ?? 0}%', l.homeStatsProgress),
            _stat(context, '${s?['audioMinutes'] ?? 0}', l.homeStatsAudio),
          ],
        ),
      ),
    );
  }

  Widget _stat(BuildContext context, String value, String label) {
    return Column(children: [
      Text(value, style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 4),
      Text(label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall),
    ]);
  }

  Widget _recentStories(BuildContext context) {
    final l = AppLocalizations.of(context);
    final stories = (_data?['recentStories'] as List?) ?? const [];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(l.homeRecent, style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      if (stories.isEmpty)
        Text(l.homeEmptyStories)
      else
        ...stories.whereType<Map<String, dynamic>>().map((s) => Card(
              child: ListTile(
                leading: const Icon(Icons.auto_stories),
                title: Text(s['title']?.toString() ?? ''),
                subtitle: Text(s['summary']?.toString() ?? '',
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            )),
    ]);
  }
}

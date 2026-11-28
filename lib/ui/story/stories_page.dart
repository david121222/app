import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../models/entitlement.dart';
import '../../services/membership_api.dart';
import '../../services/story_api.dart';
import '../../widgets/benefit_widgets.dart';
import '../../widgets/upgrade_prompt.dart';
import '../biography/biographies_page.dart';
import 'story_editor_page.dart';

/// 故事列表页（GET /api/v1/stories）。
///
/// 顶部展示本月 AI 整理额度（免费版 1 次 / 会员不限），让用户在点进编辑页
/// 被拦截之前就知道自己还剩多少次。
///
/// 当用户已有故事时，底部会展示“把故事整理成传记”的转化引导，避免用户
/// 不知道从故事怎么进入传记生成流程。
class StoriesPage extends StatefulWidget {
  const StoriesPage({super.key});

  @override
  State<StoriesPage> createState() => _StoriesPageState();
}

class _StoriesPageState extends State<StoriesPage> {
  List<Map<String, dynamic>> _stories = [];
  Entitlements _entitlements = Entitlements.empty;
  bool _loading = true;
  String? _error;
  int _page = 1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final dataFuture = StoryApi.instance.list(page: 1);
      final entitlementsFuture = MembershipApi.instance
          .entitlements()
          .catchError((_) => Entitlements.empty);
      final data = await dataFuture;
      final entitlements = await entitlementsFuture;
      final records = (data is Map<String, dynamic> ? data['records'] : null) as List?;
      if (!mounted) return;
      setState(() {
        _stories = records?.whereType<Map<String, dynamic>>().toList() ?? [];
        _entitlements = entitlements;
        _page = 1;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  Future<void> _goToBiography() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const BiographiesPage()),
    );
    _load();
  }

  Future<void> _loadMore() async {
    try {
      final next = _page + 1;
      final data = await StoryApi.instance.list(page: next);
      final records = (data is Map<String, dynamic> ? data['records'] : null) as List?;
      if (!mounted || records == null || records.isEmpty) return;
      setState(() {
        _stories.addAll(records.whereType<Map<String, dynamic>>());
        _page = next;
      });
    } catch (_) {}
  }

  Future<void> _openEditor({int? storyId}) async {
    await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => StoryEditorPage(
            storyId: storyId, entitlements: _entitlements)));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final storyQuota = _entitlements.byCode('STORY_MONTHLY');
    return Scaffold(
      appBar: AppBar(title: Text(l.storiesTitle), actions: [
        if (!_entitlements.premium) const PremiumChip(),
      ]),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openEditor(),
        child: const Icon(Icons.add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : _stories.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(l.storiesEmpty, textAlign: TextAlign.center),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(12),
                      children: [
                        // 额度提示：AI 整理是免费/会员最容易撞墙的地方。
                        if (storyQuota != null && !_entitlements.premium)
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 4),
                              child: QuotaTile(
                                  item: storyQuota,
                                  onUpgrade: () => openPlans(context)),
                            ),
                          ),
                        for (var index = 0; index < _stories.length; index++)
                          Builder(builder: (context) {
                            if (index == _stories.length - 3) _loadMore();
                            final s = _stories[index];
                            return Card(
                              child: ListTile(
                                title: Text(s['title']?.toString() ?? ''),
                                subtitle: Text(s['summary']?.toString() ?? '',
                                    maxLines: 2, overflow: TextOverflow.ellipsis),
                                trailing: s['status'] != null
                                    ? Chip(label: Text(s['status'].toString()),
                                        visualDensity: VisualDensity.compact)
                                    : null,
                                onTap: () => _openEditor(
                                    storyId: (s['storyId'] as num).toInt()),
                              ),
                            );
                          }),
                        // 故事 → 传记转化引导：已有故事时，底部展示“整理成传记”入口，
                        // 避免用户不知道怎么从故事进入传记生成流程。
                        const SizedBox(height: 12),
                        Card(
                          color: Colors.amber.shade50,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [
                                  const Icon(Icons.auto_stories,
                                      color: Colors.amber, size: 20),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      l.storyToBiographyTitle,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                              fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                ]),
                                const SizedBox(height: 8),
                                Text(l.storyToBiographyBody,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium),
                                const SizedBox(height: 12),
                                Row(children: [
                                  const Spacer(),
                                  FilledButton.tonal(
                                    onPressed: _goToBiography,
                                    child: Text(l.storyToBiographyButton),
                                  ),
                                ]),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
    );
  }
}

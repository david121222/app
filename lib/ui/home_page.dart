import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../l10n/gen/app_localizations.dart';
import '../models/entitlement.dart';
import '../services/home_api.dart';
import '../services/membership_api.dart';
import '../widgets/benefit_widgets.dart';
import '../widgets/upgrade_prompt.dart';
import 'membership/benefits_page.dart';
import 'topic/today_topic_page.dart';
import 'story/stories_page.dart';
import 'biography/biographies_page.dart';

/// 首页（GET /api/v1/home + GET /api/v1/memberships/entitlements）。
/// 美化版：左侧边栏导航 + 英雄区域 + 故事时间线 + 今日提问卡片。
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

  /// 开始录制：进入今日选题 → 语音录入流程。
  Future<void> _startRecording() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const TodayTopicPage()),
    );
    if (mounted) _load();
  }

  /// 打开故事列表。
  Future<void> _openStories() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const StoriesPage()),
    );
    if (mounted) _load();
  }

  /// 打开传记（我的书）。
  Future<void> _openBiographies() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const BiographiesPage()),
    );
    if (mounted) _load();
  }

  /// 左侧边栏导航（桌面/平板可见）
  Widget _buildSidebar(BuildContext context, AppLocalizations l) {
    return Container(
      width: 260,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          right: BorderSide(color: AppTheme.divider, width: 1),
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                const Icon(Icons.auto_stories, color: AppTheme.primary, size: 32),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'MPX',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primary,
                        letterSpacing: -0.5,
                      ),
                    ),
                    Text(
                      'Life Story',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(
              children: [
                _sidebarItem(context, l, Icons.home, 'Home', true,
                    onTap: () => _load()),
                _sidebarItem(context, l, Icons.auto_stories, 'My Stories', false,
                    onTap: () => _openStories()),
                _sidebarItem(context, l, Icons.mic, 'Record', false,
                    onTap: () => _startRecording()),
                _sidebarItem(context, l, Icons.book, 'My Book', false,
                    onTap: () => _openBiographies()),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            child: const CircleAvatar(
              radius: 20,
              backgroundImage: NetworkImage(
                'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=100&h=100&fit=crop',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sidebarItem(BuildContext context, AppLocalizations l,
      IconData icon, String title, bool isActive,
      {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: isActive ? AppTheme.primaryLight : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isActive ? AppTheme.primary : AppTheme.textSecondary,
              size: 20,
            ),
            const SizedBox(width: 16),
            Text(
              title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                color: isActive ? AppTheme.primary : AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
  /// 英雄区域（Hero section）
  Widget _buildHero(BuildContext context, AppLocalizations l) {
    return Container(
      height: 420,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        image: const DecorationImage(
          image: NetworkImage(
            'https://images.unsplash.com/photo-1455390582262-044cdead277a?w=1200&h=600&fit=crop',
          ),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withValues(alpha: 0.1),
              Colors.black.withValues(alpha: 0.4),
              Colors.black.withValues(alpha: 0.7),
            ],
          ),
        ),
        padding: const EdgeInsets.all(40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            const Text(
              'Your story,',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                height: 1.1,
              ),
            ),
            const Text(
              'beautifully told.',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Capture your memories, share your journey,\nand create a lasting legacy.',
              style: TextStyle(
                fontSize: 18,
                color: Colors.white.withValues(alpha: 0.9),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 30),
            Row(
              children: [
                _heroButton(context, 'Start Recording', Icons.mic,
                    onTap: () => _startRecording()),
                const SizedBox(width: 12),
                _heroButton(
                  context,
                  'View Plans',
                  Icons.workspace_premium,
                  isOutline: true,
                  onTap: _openBenefits,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _heroButton(BuildContext context, String label, IconData icon,
      {bool isOutline = false, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: isOutline ? Colors.transparent : Colors.white,
          border: isOutline
              ? Border.all(color: Colors.white, width: 1.5)
              : null,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: isOutline ? Colors.white : AppTheme.primary,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isOutline ? Colors.white : AppTheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 故事时间线区域
  Widget _buildTimeline(BuildContext context, AppLocalizations l) {
    final stories = (_data?['recentStories'] as List?) ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Your Story Timeline',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            TextButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.visibility, size: 18),
              label: Text(
                'View All',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondary,
                ),
              ),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (stories.isEmpty)
          Container(
            padding: const EdgeInsets.all(40),
            child: Column(
              children: [
                Icon(
                  Icons.auto_stories,
                  size: 64,
                  color: AppTheme.primaryLight,
                ),
                const SizedBox(height: 16),
                Text(
                  l.homeEmptyStories,
                  style: TextStyle(
                    fontSize: 16,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          )
        else
          SizedBox(
            height: 320,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: stories.length,
              itemBuilder: (context, index) {
                final s = stories[index] as Map<String, dynamic>;
                return _storyCard(context, s);
              },
            ),
          ),
      ],
    );
  }

  Widget _storyCard(BuildContext context, Map<String, dynamic> s) {
    return Container(
      width: 260,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(20),
            ),
            child: Image.network(
              s['coverUrl']?.toString() ??
                  'https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=400&h=260&fit=crop',
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 180,
                  color: AppTheme.primaryLight,
                  child: const Icon(
                    Icons.image,
                    color: AppTheme.primary,
                    size: 48,
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s['title']?.toString() ?? 'Untitled Story',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today,
                      size: 14,
                      color: AppTheme.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      s['createdAt']?.toString() ?? '',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Icon(
                      Icons.access_time,
                      size: 14,
                      color: AppTheme.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      ' min',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  /// 今日提问卡片（右侧侧边栏或底部卡片）
  Widget _buildTodayPrompt(BuildContext context, AppLocalizations l) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppTheme.primaryLight,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.wb_sunny,
                  color: AppTheme.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                "Today's prompt",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'What is a memory\nthat still makes\nyou smile?',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () async {
                await Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const TodayTopicPage()));
                _load();
              },
              icon: const Icon(Icons.mic, size: 20),
              label: const Text('Start recording'),
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final isDesktop = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppTheme.textSecondary),
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _load,
                        child: Text(l.actionRetry),
                      ),
                    ],
                  ),
                )
              : isDesktop
                  ? Row(
                      children: [
                        _buildSidebar(context, l),
                        Expanded(
                          child: _buildBody(context, l),
                        ),
                      ],
                    )
                  : _buildBody(context, l),
    );
  }

  Widget _buildBody(BuildContext context, AppLocalizations l) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          _buildHero(context, l),
          const SizedBox(height: 32),
          _buildTimeline(context, l),
          const SizedBox(height: 32),
          if (!(MediaQuery.of(context).size.width > 800))
            _buildTodayPrompt(context, l),
          const SizedBox(height: 24),
          if (!_entitlements.premium) ...[
            UpgradeCtaCard(entitlements: _entitlements),
            const SizedBox(height: 16),
          ],
          if (_entitlements.metered.isNotEmpty) ...[
            _buildUsageCard(context),
            const SizedBox(height: 16),
          ],
          _buildStatisticsCard(context),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildUsageCard(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 8),
          Text(
            l.benefitsUsageTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          for (final item in _entitlements.metered)
            if (item.code != 'TOPIC_DAILY')
              QuotaTile(item: item, onUpgrade: _openBenefits),
          Row(children: [
            Expanded(
              child: Text(
                l.benefitsLockedCount(_entitlements.lockedCount),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            TextButton(
                onPressed: _openBenefits, child: Text(l.actionViewBenefits)),
          ]),
        ]),
      ),
    );
  }

  Widget _buildStatisticsCard(BuildContext context) {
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
      Text(
        value,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppTheme.primary,
              fontWeight: FontWeight.w700,
            ),
      ),
      const SizedBox(height: 4),
      Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12,
          color: AppTheme.textSecondary,
        ),
      ),
    ]);
  }
}


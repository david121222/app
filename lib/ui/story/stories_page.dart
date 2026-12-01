import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../models/entitlement.dart';
import '../../services/membership_api.dart';
import '../../services/story_api.dart';
import '../biography/biographies_page.dart';
import 'story_editor_page.dart';

/// 故事列表页（GET /api/v1/stories）。
/// 美化版：标签页筛选 + 故事卡片列表 + 底部导航栏。
class StoriesPage extends StatefulWidget {
  const StoriesPage({super.key});

  @override
  State<StoriesPage> createState() => _StoriesPageState();
}

class _StoriesPageState extends State<StoriesPage>
    with SingleTickerProviderStateMixin {
  List<Map<String, dynamic>> _stories = [];
  Entitlements _entitlements = Entitlements.empty;
  bool _loading = true;
  String? _error;
  int _page = 1;
  String _tab = 'all'; // all, drafts, published
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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
        _stories = _filterByTab(records?.whereType<Map<String, dynamic>>().toList() ?? []);
        _entitlements = entitlements;
        _page = 1;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  List<Map<String, dynamic>> _filterByTab(List<Map<String, dynamic>> stories) {
    switch (_tab) {
      case 'drafts':
        return stories.where((s) => s['status'] == 'draft').toList();
      case 'published':
        return stories.where((s) => s['status'] == 'published').toList();
      default:
        return stories;
    }
  }

  Future<void> _loadMore() async {
    try {
      final next = _page + 1;
      final data = await StoryApi.instance.list(page: next);
      final records = (data is Map<String, dynamic> ? data['records'] : null) as List?;
      if (!mounted || records == null || records.isEmpty) return;
      setState(() {
        _stories.addAll(_filterByTab(records.whereType<Map<String, dynamic>>().toList()));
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

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text(
          'My Stories',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
        centerTitle: false,
        elevation: 0,
        backgroundColor: Colors.transparent,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            child: FloatingActionButton.small(
              onPressed: () => _openEditor(),
              backgroundColor: AppTheme.primary,
              child: const Icon(Icons.add, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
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
              : _stories.isEmpty
                  ? _buildEmptyState(context, l)
                  : _buildStoryList(context, l),
    );
  }

  Widget _buildEmptyState(BuildContext context, AppLocalizations l) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: AppTheme.primaryLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.auto_stories,
              color: AppTheme.primary,
              size: 48,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            l.storiesEmpty ?? 'No stories yet',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l.storiesEmptySubtitle,
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: 200,
            child: FilledButton.icon(
              onPressed: () => _openEditor(),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Create your first story'),
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildStoryList(BuildContext context, AppLocalizations l) {
    return Column(
      children: [
        // 标签栏
        Container(
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: AppTheme.cardShadow,
          ),
          child: TabBar(
            controller: _tabController,
            onTap: (index) {
              setState(() {
                _tab = index == 0 ? 'all' : index == 1 ? 'drafts' : 'published';
              });
              _load();
            },
            tabs: const [
              Tab(text: 'All'),
              Tab(text: 'Drafts'),
              Tab(text: 'Published'),
            ],
            labelColor: AppTheme.primary,
            unselectedLabelColor: AppTheme.textSecondary,
            indicator: const UnderlineTabIndicator(
              borderSide: BorderSide(color: AppTheme.primary, width: 2.5),
              insets: EdgeInsets.symmetric(horizontal: 16),
            ),
            labelStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        // 故事列表
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _stories.length + 1,
            itemBuilder: (context, index) {
              if (index == _stories.length) {
                return const SizedBox(height: 100);
              }
              final s = _stories[index];
              if (index == _stories.length - 3) _loadMore();
              return _storyCard(context, s, l);
            },
          ),
        ),
      ],
    );
  }

  Widget _storyCard(BuildContext context, Map<String, dynamic> s, AppLocalizations l) {
    final isDraft = s['status'] == 'draft';
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        children: [
          // 缩略图
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(20),
            ),
            child: Image.network(
              s['coverUrl']?.toString() ??
                  'https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=200&h=200&fit=crop',
              width: 120,
              height: 120,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 120,
                  height: 120,
                  color: AppTheme.primaryLight,
                  child: const Icon(
                    Icons.image,
                    color: AppTheme.primary,
                    size: 32,
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          s['title']?.toString() ?? 'Untitled',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: isDraft
                              ? AppTheme.primaryLight
                              : AppTheme.successLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          isDraft ? 'Draft' : 'Published',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isDraft ? AppTheme.primary : AppTheme.success,
                          ),
                        ),
                      ),
                    ],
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
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s['summary']?.toString() ?? '',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
          // 三点菜单
          Container(
            margin: const EdgeInsets.only(right: 12),
            child: PopupMenuButton<String>(
              icon: const Icon(
                Icons.more_vert,
                color: AppTheme.textSecondary,
              ),
              onSelected: (value) {
                if (value == 'edit') {
                  _openEditor(storyId: (s['storyId'] as num).toInt());
                } else if (value == 'delete') {
                  _confirmDelete(context, s);
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      const Icon(Icons.edit, size: 18, color: AppTheme.primary),
                      const SizedBox(width: 8),
                      const Text('Edit'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      const Icon(Icons.delete, size: 18, color: AppTheme.error),
                      const SizedBox(width: 8),
                      Text(
                        'Delete',
                        style: TextStyle(color: AppTheme.error),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Map<String, dynamic> s) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete story?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      // TODO: 调用删除 API
      _load();
    }
  }
}

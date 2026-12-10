import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../l10n/gen/app_localizations.dart';
import 'home_page.dart';
import 'story/stories_page.dart';
import 'topic/today_topic_page.dart';
import 'friends/friends_page.dart';
import 'chat/chat_page.dart';
import 'profile/profile_page.dart';

/// 底部导航：Home / Albums / + / Discover / Profile。
/// 传记可从“故事”页的“整理成传记”入口进入。
class RootPage extends StatefulWidget {
  const RootPage({super.key});

  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [
          HomePage(),
          StoriesPage(),
          FriendsPage(),
          ChatPage(),
          ProfilePage(),
        ],
      ),
      floatingActionButton: Container(
        margin: const EdgeInsets.only(bottom: 8),
        child: FloatingActionButton(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const TodayTopicPage()),
            );
          },
          backgroundColor: AppTheme.primary,
          child: const Icon(Icons.add, color: Colors.white, size: 28),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        color: Colors.white,
        elevation: 8,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navItem(0, Icons.home_outlined, Icons.home, l.navToday),
            _navItem(1, Icons.auto_stories_outlined, Icons.auto_stories, l.navStories),
            const SizedBox(width: 48), // 为 FAB 留出空间
            _navItem(3, Icons.search_outlined, Icons.search, l.navChat),
            _navItem(4, Icons.person_outline, Icons.person, l.navProfile),
          ],
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, IconData activeIcon, String label) {
    final isSelected = _index == index;
    return GestureDetector(
      onTap: () => setState(() => _index = index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isSelected ? activeIcon : icon,
            color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

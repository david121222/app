import 'package:flutter/material.dart';

import '../l10n/gen/app_localizations.dart';
import 'home_page.dart';
import 'story/stories_page.dart';
import 'friends/friends_page.dart';
import 'chat/chat_page.dart';
import 'profile/profile_page.dart';

/// 底部导航：Today / Stories / Friends / Chat / Profile。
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
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home), label: l.navToday),
          NavigationDestination(icon: const Icon(Icons.auto_stories_outlined),
              selectedIcon: const Icon(Icons.auto_stories), label: l.navStories),
          NavigationDestination(icon: const Icon(Icons.people_outlined),
              selectedIcon: const Icon(Icons.people), label: l.navFriends),
          NavigationDestination(icon: const Icon(Icons.chat_outlined),
              selectedIcon: const Icon(Icons.chat), label: l.navChat),
          NavigationDestination(icon: const Icon(Icons.person_outline),
              selectedIcon: const Icon(Icons.person), label: l.navProfile),
        ],
      ),
    );
  }
}

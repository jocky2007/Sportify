import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'live_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';
import 'sports_screen.dart';

/// The main shell shown after login. It owns the Bottom Navigation Bar and
/// switches between the four tabs: Home, Sports, Search and Profile.
///
/// IndexedStack keeps every tab alive in the background, so for example
/// the text typed in Search is still there when you come back to it.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  // Index of the currently selected tab (0 = Home).
  int _currentIndex = 0;

  // Tabs: 0 = Home, 1 = Sports, 2 = Live, 3 = Search, 4 = Profile.
  static const int profileTab = 4;

  void _onTabSelected(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomeScreen(onProfileTap: () => _onTabSelected(profileTab)),
          const SportsScreen(),
          const LiveScreen(),
          const SearchScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabSelected,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.emoji_events_outlined),
            activeIcon: Icon(Icons.emoji_events),
            label: 'Sports',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.sensors_outlined),
            activeIcon: Icon(Icons.sensors),
            label: 'Live',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search_outlined),
            activeIcon: Icon(Icons.search_rounded),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

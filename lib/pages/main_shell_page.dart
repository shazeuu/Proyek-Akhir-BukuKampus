import 'package:flutter/material.dart';

import 'catalog_page.dart';
import 'profile_page.dart';
import 'reading_list_page.dart';
import 'review_page.dart';

/// Kerangka navigasi utama dengan 4 tab BottomNavigationBar.
class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  int _currentIndex = 0;

  // Berpindah tab di NavigationBar tanpa menutup bar bawah.
  void changeTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      CatalogPage(
        onOpenReadingHistory: () => changeTab(1),
      ),
      const ReadingListPage(),
      const ReviewPage(),
      ProfilePage(
        onOpenReadingList: () => changeTab(1),
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        key: const Key('main_nav_bar'),
        selectedIndex: _currentIndex,
        onDestinationSelected: changeTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Katalog',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmarks_outlined),
            selectedIcon: Icon(Icons.bookmarks),
            label: 'Riwayat Bacaan',
          ),
          NavigationDestination(
            icon: Icon(Icons.rate_review_outlined),
            selectedIcon: Icon(Icons.rate_review),
            label: 'Ulasan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

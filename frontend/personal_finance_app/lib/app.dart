import 'package:flutter/material.dart';
import 'core/widgets/bottom_nav_bar.dart';
import 'features/home/presentation/pages/home_page.dart';
import 'features/activity/presentation/pages/activity_page.dart';
import 'features/calendar/presentation/pages/calendar_page.dart';
import 'features/rehber/presentation/pages/guide_page.dart';

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  int _currentIndex = 0;

  static const _pages = [
    HomePage(),
    ActivityPage(),
    CalendarPage(),
    GuidePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}

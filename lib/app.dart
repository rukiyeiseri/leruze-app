import 'package:flutter/material.dart';
import 'core/widgets/banner_ad_widget.dart';
import 'core/widgets/bottom_nav_bar.dart';
import 'core/widgets/guest_guard.dart';
import 'features/auth/auth_service.dart';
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

  static const _guestLockedTabs = {3};

  static const _pages = [
    HomePage(),
    ActivityPage(),
    CalendarPage(),
    GuidePage(),
  ];

  static const _guestHints = {
    3: 'Hedef belirlemek ve kaydetmek için bir hesap oluşturun veya giriş yapın.',
  };

  void _onTabTap(int index) {
    setState(() => _currentIndex = index);

    if (AuthService.isGuest && _guestLockedTabs.contains(index)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        GuestGuard.showLoginPrompt(
          context,
          featureHint: _guestHints[index],
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BannerAdWidget(),
          AppBottomNavBar(
            currentIndex: _currentIndex,
            onTap: _onTabTap,
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../widgets/custom_bottom_nav_bar.dart';
import 'home_screen.dart';
import 'wardrobe_screen.dart';
import 'ai_stylist_screen.dart';
import 'calendar_screen.dart';
import 'profile_screen.dart';

/// Main shell screen hosting the bottom navigation and all 5 primary screens.
class MainNavigationScreen extends StatefulWidget {
  final int initialIndex;

  const MainNavigationScreen({super.key, this.initialIndex = 0});

  @override
  State<MainNavigationScreen> createState() => MainNavigationScreenState();
}

class MainNavigationScreenState extends State<MainNavigationScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  /// Public method for child widgets to switch tabs.
  void switchTab(int index) {
    setState(() => _currentIndex = index);
  }

  /// Build fresh widget instances each time so StatefulWidget State objects
  /// are properly managed. Do NOT use static const here.
  List<Widget> get _screens => [
    const HomeScreen(),
    const WardrobeScreen(),
    const AiStylistScreen(),
    const CalendarScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final screens = _screens;
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // AppColors.background — must NOT be transparent
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
        child: KeyedSubtree(
          key: ValueKey<int>(_currentIndex),
          child: screens[_currentIndex],
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}

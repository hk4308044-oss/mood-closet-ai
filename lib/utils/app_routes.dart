import 'package:flutter/material.dart';
import '../screens/splash_screen.dart';
import '../screens/login_screen.dart';
import '../screens/main_navigation_screen.dart';

/// App route definitions and route generator.
class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String mainNav = '/main_nav';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return PageRouteBuilder(
          pageBuilder: (context, animation, secondary) => const SplashScreen(),
          transitionsBuilder: (context, animation, secondary, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        );
      case login:
        return PageRouteBuilder(
          pageBuilder: (context, animation, secondary) => const LoginScreen(),
          transitionsBuilder: (context, animation, secondary, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        );
      case mainNav:
        final initialIndex = settings.arguments as int? ?? 0;
        return PageRouteBuilder(
          pageBuilder: (context, animation, secondary) =>
              MainNavigationScreen(initialIndex: initialIndex),
          transitionsBuilder: (context, animation, secondary, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        );
      default:
        return MaterialPageRoute(
          builder: (context) => const SplashScreen(),
        );
    }
  }
}

import 'package:flutter/material.dart';
import '../../Presentation/screens/watch_home_screen.dart';

class AppRouter {
  static const String initialRoute = '/';

  static Map<String, WidgetBuilder> get routes {
    return {
      '/': (context) => const WatchHomeScreen(),
    };
  }
}

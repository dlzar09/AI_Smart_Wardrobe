import 'package:flutter/material.dart';

import 'core/constants/app_theme.dart';
import 'core/router/app_router.dart';
import 'core/widgets/keyboard_dismiss_watcher.dart';

class WardropApp extends StatelessWidget {
  const WardropApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Wardrop',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // Dark theme follows once the "Theme / Dark" tokens are pulled from Figma.
      themeMode: ThemeMode.light,
      routerConfig: appRouter,
      builder: (context, child) =>
          KeyboardDismissWatcher(child: child ?? const SizedBox.shrink()),
    );
  }
}

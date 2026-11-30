import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/app_assets.dart';
import 'app_icon.dart';

/// 40px round icon button with the chevron-left glyph (Top Bar back action).
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.onPressed});

  /// Defaults to popping the current route.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 40,
      child: IconButton(
        tooltip: 'Back',
        padding: EdgeInsets.zero,
        onPressed: onPressed ??
            () {
              if (context.canPop()) context.pop();
            },
        icon: const AppIcon(AppIcons.chevronLeft),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';

/// Sticky "Action Bar": canvas background, hairline top border, actions
/// stacked with 8px gaps, sitting above the home-indicator safe area — and
/// above the keyboard while one is open, so forms can be submitted directly.
/// Always used as a Scaffold's `bottomNavigationBar`.
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final bar = DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.bgCanvas,
        border: Border(top: BorderSide(color: AppColors.borderSubtle)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: AppSpacing.s12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s20,
            AppSpacing.s12,
            AppSpacing.s20,
            AppSpacing.s4,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.s8),
                children[i],
              ],
            ],
          ),
        ),
      ),
    );
    return Padding(padding: EdgeInsets.only(bottom: keyboard), child: bar);
  }
}

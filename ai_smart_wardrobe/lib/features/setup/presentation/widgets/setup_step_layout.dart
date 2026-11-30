import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import 'step_progress.dart';

/// Shared frame for the setup steps: header (back · progress · Skip),
/// scrollable content and a sticky action bar.
class SetupStepLayout extends StatelessWidget {
  const SetupStepLayout({
    super.key,
    required this.step,
    required this.onSkip,
    required this.children,
    required this.actions,
  });

  final int step;
  final VoidCallback onSkip;
  final List<Widget> children;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightScreenOverlay,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s8,
                  AppSpacing.s4,
                  AppSpacing.s12,
                  AppSpacing.s4,
                ),
                child: Row(
                  children: [
                    // After sign-up the flow starts fresh, so step 1 may have
                    // nothing to go back to.
                    if (context.canPop())
                      const AppBackButton()
                    else
                      const SizedBox(width: 40),
                    const SizedBox(width: AppSpacing.s8),
                    Expanded(child: StepProgress(step: step)),
                    const SizedBox(width: AppSpacing.s8),
                    AppButton(
                      label: 'Skip',
                      variant: AppButtonVariant.ghost,
                      size: AppButtonSize.small,
                      fullWidth: false,
                      onPressed: onSkip,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s20,
                    AppSpacing.s12,
                    AppSpacing.s20,
                    AppSpacing.s32,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: children,
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: BottomActionBar(children: actions),
      ),
    );
  }
}

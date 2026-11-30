import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/screen_intro.dart';
import '../cubit/setup_cubit.dart';
import '../widgets/color_swatch_tile.dart';
import '../widgets/setup_step_layout.dart';

/// 09 · Setup — Favorite Colors (step 2 of 4)
class SetupColorsScreen extends StatelessWidget {
  const SetupColorsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SetupCubit, SetupState>(
      builder: (context, state) {
        final cubit = context.read<SetupCubit>();
        final count = state.preferences.favoriteColorIds.length;
        void next() => context.push(AppRoutes.setupLocation);

        return SetupStepLayout(
          step: 2,
          onSkip: next,
          actions: [
            AppButton(
              label: count == 0
                  ? 'Continue'
                  : 'Continue · $count ${count == 1 ? 'color' : 'colors'}',
              onPressed: count == 0 ? null : next,
            ),
          ],
          children: [
            const SizedBox(height: AppSpacing.s4),
            const ScreenIntro(
              overline: 'Step 2 of 4',
              title: 'Colors you love wearing',
              body: 'We’ll lean on these when combining pieces — and keep them '
                  'close to your face.',
            ),
            const SizedBox(height: AppSpacing.s24),
            LayoutBuilder(
              builder: (context, constraints) {
                const perRow = 4;
                final spacing =
                    (constraints.maxWidth - perRow * ColorSwatchTile.width) /
                        (perRow - 1);
                return Wrap(
                  spacing: spacing,
                  runSpacing: AppSpacing.s20,
                  children: [
                    for (final option in state.options.colors)
                      ColorSwatchTile(
                        option: option,
                        selected: state.isColorSelected(option.id),
                        onTap: () => cubit.toggleFavoriteColor(option.id),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: AppSpacing.s20),
            Text('Colors you’d rather avoid', style: AppTextStyles.titleSmall),
            const SizedBox(height: AppSpacing.s12),
            Wrap(
              spacing: AppSpacing.s8,
              runSpacing: AppSpacing.s8,
              children: [
                for (final color in state.options.avoidColors)
                  AppChip(
                    label: color,
                    selected: state.isAvoided(color),
                    onTap: () => cubit.toggleAvoidColor(color),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

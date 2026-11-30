import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/screen_intro.dart';
import '../cubit/setup_cubit.dart';
import '../widgets/setup_step_layout.dart';
import '../widgets/style_card.dart';

/// 08 · Setup — Personal Style (step 1 of 4)
class SetupStyleScreen extends StatelessWidget {
  const SetupStyleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SetupCubit, SetupState>(
      builder: (context, state) {
        final cubit = context.read<SetupCubit>();
        final count = state.preferences.styleIds.length;
        void next() => context.push(AppRoutes.setupColors);

        return SetupStepLayout(
          step: 1,
          onSkip: next,
          actions: [
            AppButton(
              label: count == 0 ? 'Continue' : 'Continue · $count selected',
              onPressed: count == 0 ? null : next,
            ),
          ],
          children: [
            const SizedBox(height: AppSpacing.s4),
            const ScreenIntro(
              overline: 'Step 1 of 4',
              title: 'What’s your style?',
              body: 'Pick up to three. We’ll use them to balance every outfit — '
                  'you can change this anytime.',
            ),
            const SizedBox(height: AppSpacing.s20),
            LayoutBuilder(
              builder: (context, constraints) {
                const gap = AppSpacing.s12;
                final cardWidth = (constraints.maxWidth - gap) / 2;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final option in state.options.styles)
                      SizedBox(
                        width: cardWidth,
                        child: StyleCard(
                          option: option,
                          selected: state.isStyleSelected(option.id),
                          onTap: () => cubit.toggleStyle(option.id),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }
}

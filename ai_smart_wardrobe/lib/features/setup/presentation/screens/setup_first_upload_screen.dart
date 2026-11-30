import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/screen_intro.dart';
import '../cubit/setup_cubit.dart';
import '../widgets/setup_step_layout.dart';
import '../widgets/upload_collage.dart';

/// 11 · Setup — First Upload (step 4 of 4)
///
/// "Take photos" and "Upload from gallery" finish setup for now; they will open
/// the camera / gallery once the Digital Wardrobe add-item flow is built.
class SetupFirstUploadScreen extends StatelessWidget {
  const SetupFirstUploadScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SetupCubit, SetupState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == SetupStatus.completed) {
          context.go(AppRoutes.home);
        } else if (state.status == SetupStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage ?? 'Could not save.')),
          );
        }
      },
      builder: (context, state) {
        final cubit = context.read<SetupCubit>();
        final saving = state.status == SetupStatus.saving;

        return SetupStepLayout(
          step: 4,
          onSkip: cubit.finish,
          actions: [
            AppButton(
              label: 'Take photos',
              leadingIcon: AppIcons.camera,
              isLoading: saving,
              onPressed: cubit.finish,
            ),
            AppButton(
              label: 'Upload from gallery',
              variant: AppButtonVariant.secondary,
              leadingIcon: AppIcons.image,
              onPressed: saving ? null : cubit.finish,
            ),
            AppButton(
              label: 'I’ll do this later',
              variant: AppButtonVariant.ghost,
              size: AppButtonSize.small,
              fullWidth: false,
              onPressed: saving ? null : cubit.finish,
            ),
          ],
          children: [
            const UploadCollage(),
            const SizedBox(height: AppSpacing.s24),
            const ScreenIntro(
              overline: 'Step 4 of 4',
              title: 'Let’s build your digital wardrobe',
              body: 'Add 5 pieces to unlock your first outfit. AI removes the '
                  'background and tags everything for you.',
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.s16),
              decoration: BoxDecoration(
                color: AppColors.bgSurface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: const Column(
                children: [
                  _Tip('Lay items flat or hang them on a plain wall'),
                  SizedBox(height: AppSpacing.s12),
                  _Tip('Daylight works best — one item per photo'),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Tip extends StatelessWidget {
  const _Tip(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const AppIcon(
          AppIcons.checkCircle,
          size: 18,
          color: AppColors.statusSuccess,
        ),
        const SizedBox(width: AppSpacing.s10),
        Expanded(child: Text(text, style: AppTextStyles.bodyMedium)),
      ],
    );
  }
}

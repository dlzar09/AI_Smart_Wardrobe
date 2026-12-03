import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/item_image.dart';
import '../cubit/add_item_cubit.dart';

/// 06 · Add — AI Analysis
class AiAnalysisScreen extends StatefulWidget {
  const AiAnalysisScreen({super.key, required this.photo});

  /// The captured or picked photo.
  final Uint8List? photo;

  @override
  State<AiAnalysisScreen> createState() => _AiAnalysisScreenState();
}

class _AiAnalysisScreenState extends State<AiAnalysisScreen> {
  @override
  void initState() {
    super.initState();
    final photo = widget.photo;
    if (photo != null) context.read<AddItemCubit>().start(photo);
  }

  void _cancel() =>
      context.canPop() ? context.pop() : context.go(AppRoutes.wardrobe);

  @override
  Widget build(BuildContext context) {
    final heroHeight = math.min(330.0, MediaQuery.sizeOf(context).height * 0.39);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightScreenOverlay,
      child: BlocConsumer<AddItemCubit, AddItemState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          if (state.status == AddItemStatus.ready) {
            context.pushReplacement(AppRoutes.addReview);
          } else if (state.status == AddItemStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message ?? 'Analysis failed. Try again.'),
              ),
            );
            _cancel();
          }
        },
        builder: (context, state) {
          if (widget.photo == null && state.imagePath == null) {
            // Opened without a photo (e.g. a reload on web).
            WidgetsBinding.instance.addPostFrameCallback((_) => _cancel());
          }
          return Scaffold(
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  AppTopBar(title: 'Adding to wardrobe', onBack: _cancel),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.s20,
                        AppSpacing.s8,
                        AppSpacing.s20,
                        AppSpacing.s24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            height: heroHeight,
                            child: _ScanningPhoto(
                              imagePath: state.imagePath,
                              bytes: widget.photo,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s20),
                          const _Heading(),
                          const SizedBox(height: AppSpacing.s20),
                          _Steps(
                            completed: state.completedSteps,
                            progress: state.progress,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: BottomActionBar(
              children: [
                AppButton(
                  label: 'Cancel',
                  variant: AppButtonVariant.ghost,
                  onPressed: _cancel,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Photo with the "AI analysing" pill and a clay scan line sweeping over it.
class _ScanningPhoto extends StatefulWidget {
  const _ScanningPhoto({required this.imagePath, required this.bytes});

  final String? imagePath;
  final Uint8List? bytes;

  @override
  State<_ScanningPhoto> createState() => _ScanningPhotoState();
}

class _ScanningPhotoState extends State<_ScanningPhoto>
    with SingleTickerProviderStateMixin {
  late final _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.xl);
    final Widget photo = widget.imagePath != null
        ? ItemImage(widget.imagePath!, borderRadius: radius)
        : widget.bytes != null
            ? ClipRRect(
                borderRadius: radius,
                child: Image.memory(
                  widget.bytes!,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                ),
              )
            : DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.bgImage,
                  borderRadius: radius,
                ),
              );

    return ClipRRect(
      borderRadius: radius,
      child: Stack(
        fit: StackFit.expand,
        children: [
          photo,
          AnimatedBuilder(
            animation: _sweep,
            builder: (context, _) => Align(
              alignment: Alignment(0, -1 + 2 * _sweep.value),
              child: Container(
                height: 2,
                decoration: BoxDecoration(
                  color: AppColors.accentDefault,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accentDefault.withValues(alpha: 0.45),
                      blurRadius: 18,
                      spreadRadius: 4,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 14,
            left: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: AppSpacing.s4,
              ),
              decoration: BoxDecoration(
                color: AppColors.accentSubtle,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppIcon(
                    AppIcons.sparkles,
                    size: 14,
                    color: AppColors.accentDefault,
                  ),
                  const SizedBox(width: AppSpacing.s4),
                  Text(
                    'AI analysing',
                    style: AppTextStyles.labelMedium
                        .copyWith(color: AppColors.textAccent),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox.square(
          dimension: 44,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.expand(
                child: CircularProgressIndicator(
                  strokeWidth: 1.75,
                  color: AppColors.accentDefault,
                  backgroundColor: AppColors.accentSubtle,
                ),
              ),
              AppIcon(
                AppIcons.sparkles,
                size: 18,
                color: AppColors.accentDefault,
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Analysing your piece…', style: AppTextStyles.titleLarge),
              const SizedBox(height: AppSpacing.s2),
              Text(
                'Usually takes about 5 seconds',
                style: AppTextStyles.bodySmall
                    .copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps({required this.completed, required this.progress});

  final int completed;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        children: [
          for (var i = 0; i < AddItemState.steps.length; i++) ...[
            if (i > 0) const SizedBox(height: 14),
            Row(
              children: [
                SizedBox.square(
                  dimension: 24,
                  child: i < completed
                      ? Container(
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: AppColors.statusSuccess,
                            shape: BoxShape.circle,
                          ),
                          child: const AppIcon(
                            AppIcons.check,
                            size: 14,
                            color: AppColors.iconInverse,
                          ),
                        )
                      : i == completed
                          ? const CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.accentDefault,
                              backgroundColor: AppColors.accentSubtle,
                            )
                          : Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.borderDefault,
                                  width: 1.5,
                                ),
                              ),
                            ),
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Text(
                    AddItemState.steps[i],
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: i <= completed
                          ? AppColors.textPrimary
                          : AppColors.textTertiary,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.s16),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: progress),
                    duration: const Duration(milliseconds: 600),
                    builder: (context, value, _) => LinearProgressIndicator(
                      value: value,
                      minHeight: 6,
                      color: AppColors.accentDefault,
                      backgroundColor: AppColors.bgMuted,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Text(
                '${(progress * 100).round()}%',
                style:
                    AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

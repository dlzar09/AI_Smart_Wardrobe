import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/screen_intro.dart';
import '../cubit/setup_cubit.dart';
import '../widgets/feature_row.dart';
import '../widgets/location_hero.dart';
import '../widgets/setup_step_layout.dart';

/// 10 · Setup — Location & Weather (step 3 of 4)
class SetupLocationScreen extends StatelessWidget {
  const SetupLocationScreen({super.key});

  void _next(BuildContext context) => context.push(AppRoutes.setupUpload);

  Future<void> _enterCity(BuildContext context) async {
    final cubit = context.read<SetupCubit>();
    final city = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bgCanvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (_) => _CitySheet(initialCity: cubit.state.preferences.city),
    );
    if (city == null || city.trim().isEmpty || !context.mounted) return;
    cubit.setCity(city);
    _next(context);
  }

  @override
  Widget build(BuildContext context) {
    return SetupStepLayout(
      step: 3,
      onSkip: () => _next(context),
      actions: [
        AppButton(
          label: 'Allow location access',
          leadingIcon: AppIcons.navigation,
          onPressed: () {
            context.read<SetupCubit>().allowDeviceLocation();
            _next(context);
          },
        ),
        AppButton(
          label: 'Enter city manually',
          variant: AppButtonVariant.ghost,
          size: AppButtonSize.small,
          fullWidth: false,
          onPressed: () => _enterCity(context),
        ),
      ],
      children: const [
        LocationHero(),
        SizedBox(height: AppSpacing.s24),
        ScreenIntro(
          overline: 'Step 3 of 4',
          title: 'Dress for the weather, automatically',
          body: 'Allow location so your stylist can check the forecast first. '
              'We only use your city — never your precise location history.',
        ),
        SizedBox(height: AppSpacing.s20),
        FeatureRow(
          icon: AppIcons.thermometer,
          title: 'Temperature-smart layers',
          subtitle: 'Coats and knits only when you need them',
        ),
        SizedBox(height: AppSpacing.s16),
        FeatureRow(
          icon: AppIcons.umbrella,
          title: 'Rain-ready picks',
          subtitle: 'Trench and boots when showers are likely',
        ),
        SizedBox(height: AppSpacing.s16),
        FeatureRow(
          icon: AppIcons.clock,
          title: 'Ready by 7 AM',
          subtitle: 'Your outfit is waiting when you wake up',
        ),
      ],
    );
  }
}

class _CitySheet extends StatefulWidget {
  const _CitySheet({this.initialCity});

  final String? initialCity;

  @override
  State<_CitySheet> createState() => _CitySheetState();
}

class _CitySheetState extends State<_CitySheet> {
  late final _controller = TextEditingController(text: widget.initialCity);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => Navigator.of(context).pop(_controller.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.s24,
        AppSpacing.s24,
        AppSpacing.s24,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.s24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Your city', style: AppTextStyles.titleMedium),
          const SizedBox(height: AppSpacing.s4),
          Text(
            'We use it only to check the forecast.',
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.s16),
          TextField(
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            style: AppTextStyles.bodyLarge,
            decoration: InputDecoration(
              hintText: 'e.g. Paris',
              hintStyle:
                  AppTextStyles.bodyLarge.copyWith(color: AppColors.textTertiary),
              filled: true,
              fillColor: AppColors.bgSurface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s16,
                vertical: 14,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                borderSide: const BorderSide(color: AppColors.borderDefault),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                borderSide:
                    const BorderSide(color: AppColors.borderStrong, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          AppButton(label: 'Save city', onPressed: _submit),
        ],
      ),
    );
  }
}

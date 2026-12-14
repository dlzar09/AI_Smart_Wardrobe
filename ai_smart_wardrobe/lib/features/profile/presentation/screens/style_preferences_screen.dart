import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/segmented_control.dart';
import '../../../../core/widgets/settings_list.dart';
import '../../../../core/widgets/swatch_button.dart';
import '../../../setup/domain/entities/style_preferences_entity.dart';
import '../cubit/settings_cubits.dart';

/// 08 · 04 Profile — Style Preferences
class StylePreferencesScreen extends StatelessWidget {
  const StylePreferencesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightScreenOverlay,
      child: BlocConsumer<StylePreferencesCubit, StylePreferencesState>(
        listenWhen: (previous, current) => !previous.saved && current.saved,
        listener: (context, state) => context.pop(),
        builder: (context, state) {
          final cubit = context.read<StylePreferencesCubit>();
          final p = state.preferences;
          Widget title(String t) => Padding(
                padding: const EdgeInsets.only(top: AppSpacing.s24, bottom: AppSpacing.s12),
                child: Text(t, style: AppTextStyles.titleSmall),
              );
          return Scaffold(
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  const AppTopBar(title: 'Style preferences'),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.s20,
                        0,
                        AppSpacing.s20,
                        AppSpacing.s32,
                      ),
                      children: [
                        title('Your styles'),
                        Wrap(
                          spacing: AppSpacing.s8,
                          runSpacing: AppSpacing.s8,
                          children: [
                            for (final id in StylePreferencesState.styles)
                              AppChip(
                                label: id[0].toUpperCase() + id.substring(1),
                                size: AppChipSize.medium,
                                selected: p.styleIds.contains(id),
                                onTap: () => cubit.toggleStyle(id),
                              ),
                          ],
                        ),
                        title('Favorite colors'),
                        SizedBox(
                          height: 84,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: state.colors.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: AppSpacing.s12),
                            itemBuilder: (_, i) {
                              final c = state.colors[i];
                              return SwatchButton(
                                name: c.name,
                                argb: c.argb,
                                selected: p.favoriteColorIds.contains(c.id),
                                onTap: () => cubit.toggleColor(c.id),
                              );
                            },
                          ),
                        ),
                        title('Colors to avoid'),
                        Wrap(
                          spacing: AppSpacing.s8,
                          runSpacing: AppSpacing.s8,
                          children: [
                            for (final c in state.avoidOptions)
                              AppChip(
                                label: c,
                                size: AppChipSize.medium,
                                selected: p.avoidColors.contains(c),
                                onTap: () => cubit.toggleAvoid(c),
                              ),
                          ],
                        ),
                        title('Preferred fit'),
                        SegmentedControl<PreferredFit>(
                          segments: const [
                            (PreferredFit.relaxed, 'Relaxed'),
                            (PreferredFit.regular, 'Regular'),
                            (PreferredFit.tailored, 'Tailored'),
                          ],
                          selected: p.fit,
                          onChanged: cubit.setFit,
                        ),
                        title('Comfort & habits'),
                        SettingsList(
                          rows: [
                            SettingsRow(
                              icon: AppIcons.ruler,
                              title: 'Flat shoes on weekdays',
                              subtitle: 'No heels Monday to Friday',
                              toggle: p.flatShoesOnWeekdays,
                              onToggle: cubit.setFlatShoes,
                            ),
                            SettingsRow(
                              icon: AppIcons.shirt,
                              title: 'Avoid wool next to skin',
                              subtitle: 'We’ll add a layer underneath',
                              toggle: p.avoidWoolNextToSkin,
                              onToggle: cubit.setAvoidWool,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: BottomActionBar(
              children: [
                AppButton(
                  label: 'Save preferences',
                  onPressed: state.loaded ? cubit.save : null,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

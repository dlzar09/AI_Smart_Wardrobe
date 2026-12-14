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
import '../../../../core/widgets/round_icon_button.dart';
import '../../../../core/widgets/settings_list.dart';
import '../../../../core/widgets/user_avatar.dart';
import '../cubit/profile_cubit.dart';

/// 08 · 03 Profile
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _open(BuildContext context, String route) async {
    await context.push(route);
    if (context.mounted) await context.read<ProfileCubit>().refreshUser();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightScreenOverlay,
      child: BlocConsumer<ProfileCubit, ProfileState>(
        listenWhen: (previous, current) => current.signedOut,
        listener: (context, state) => context.go(AppRoutes.welcome),
        builder: (context, state) {
          final cubit = context.read<ProfileCubit>();
          final user = state.user;
          return SafeArea(
            bottom: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s20,
                AppSpacing.s8,
                AppSpacing.s20,
                AppSpacing.s32,
              ),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ACCOUNT',
                            style: AppTextStyles.overline
                                .copyWith(color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          Text('Profile', style: AppTextStyles.displayLarge),
                        ],
                      ),
                    ),
                    RoundIconButton(
                      icon: AppIcons.settings,
                      label: 'Account settings',
                      onTap: () => _open(context, AppRoutes.account),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s16),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.s16),
                  decoration: BoxDecoration(
                    color: AppColors.bgSurface,
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    border: Border.all(color: AppColors.borderSubtle),
                  ),
                  child: Row(
                    children: [
                      UserAvatar(
                        initials: user?.initials ?? '',
                        photoPath: user?.photoPath,
                        size: 72,
                      ),
                      const SizedBox(width: AppSpacing.s16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.fullName ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.titleLarge,
                            ),
                            Text(
                              user?.email ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodySmall
                                  .copyWith(color: AppColors.textSecondary),
                            ),
                            if (state.styleNames.isNotEmpty) ...[
                              const SizedBox(height: AppSpacing.s6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: AppSpacing.s4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.accentSubtle,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.full),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const AppIcon(
                                      AppIcons.sparkles,
                                      size: 13,
                                      color: AppColors.accentDefault,
                                    ),
                                    const SizedBox(width: AppSpacing.s4),
                                    Text(
                                      state.styleNames.join(' · '),
                                      style: AppTextStyles.labelSmall
                                          .copyWith(color: AppColors.textAccent),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      AppButton(
                        label: 'Edit',
                        variant: AppButtonVariant.outline,
                        size: AppButtonSize.small,
                        fullWidth: false,
                        onPressed: () => _open(context, AppRoutes.account),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s12),
                Row(
                  children: [
                    for (final (value, label) in [
                      (state.pieces, 'Pieces'),
                      (state.outfits, 'Outfits'),
                      (state.saved, 'Saved'),
                    ]) ...[
                      if (label != 'Pieces') const SizedBox(width: AppSpacing.s10),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.bgSurface,
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            border: Border.all(color: AppColors.borderSubtle),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$value',
                                style: AppTextStyles.titleLarge
                                    .copyWith(fontWeight: FontWeight.w500),
                              ),
                              Text(
                                label,
                                style: AppTextStyles.bodySmall
                                    .copyWith(color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppSpacing.s12),
                _StyleDna(
                  colors: state.dnaColors,
                  tags: state.dnaTags,
                  onTap: () => _open(context, AppRoutes.stylePreferences),
                ),
                const SizedBox(height: AppSpacing.s24),
                SettingsList(
                  title: 'Outfits',
                  rows: [
                    SettingsRow(
                      icon: AppIcons.heart,
                      title: 'Favorites',
                      value: '${state.saved}',
                      onTap: () => context.go(AppRoutes.favorites),
                    ),
                    SettingsRow(
                      icon: AppIcons.history,
                      title: 'Outfit history',
                      onTap: () => context.push(AppRoutes.outfitHistory),
                    ),
                    SettingsRow(
                      icon: AppIcons.palette,
                      title: 'Style preferences',
                      onTap: () => _open(context, AppRoutes.stylePreferences),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s24),
                SettingsList(
                  title: 'Settings',
                  rows: [
                    SettingsRow(
                      icon: AppIcons.bell,
                      title: 'Notifications',
                      onTap: () => context.push(AppRoutes.notifications),
                    ),
                    SettingsRow(
                      icon: AppIcons.cloudSun,
                      title: 'Weather & location',
                      onTap: () => context.push(AppRoutes.weatherLocation),
                    ),
                    SettingsRow(
                      icon: AppIcons.user,
                      title: 'Account',
                      onTap: () => _open(context, AppRoutes.account),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s16),
                SettingsList(
                  rows: [
                    SettingsRow(
                      icon: AppIcons.logOut,
                      title: 'Sign out',
                      destructive: true,
                      onTap: cubit.signOut,
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StyleDna extends StatelessWidget {
  const _StyleDna({required this.colors, required this.tags, required this.onTap});

  final List<int> colors;
  final List<String> tags;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.accentSubtle,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('Your style DNA', style: AppTextStyles.titleSmall),
                  ),
                  const AppIcon(
                    AppIcons.chevronRight,
                    size: 16,
                    color: AppColors.accentDefault,
                  ),
                ],
              ),
              Text(
                'Learned from what you actually wear',
                style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.s12),
              if (colors.isEmpty)
                Text(
                  'Add a few pieces and wear them — your palette shows up here.',
                  style: AppTextStyles.bodySmall,
                )
              else
                Row(
                  children: [
                    for (final c in colors)
                      Container(
                        width: 26,
                        height: 26,
                        margin: const EdgeInsets.only(right: AppSpacing.s8),
                        decoration: BoxDecoration(
                          color: Color(c),
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.borderSubtle),
                        ),
                      ),
                  ],
                ),
              if (tags.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.s12),
                Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s8,
                  children: [
                    for (final t in tags)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.bgSubtle.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: Text(
                          t,
                          style: AppTextStyles.caption
                              .copyWith(color: AppColors.textSecondary),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/settings_list.dart';
import '../../../../core/widgets/user_avatar.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../cubit/account_cubit.dart';

/// 08 · 07 Profile — Account Settings
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  Future<void> _changePhoto(BuildContext context) async {
    final cubit = context.read<AccountCubit>();
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      imageQuality: 85,
    );
    if (file != null) await cubit.photoPicked(await file.readAsBytes());
  }

  Future<void> _export(BuildContext context) async {
    final json = await context.read<AccountCubit>().exportData();
    if (json == null) return;
    await SharePlus.instance.share(
      ShareParams(text: json, subject: 'My Wardrop data'),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final cubit = context.read<AccountCubit>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => Dialog(
        backgroundColor: AppColors.bgSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Delete your account?', style: AppTextStyles.titleMedium),
              const SizedBox(height: AppSpacing.s8),
              Text(
                'Your wardrobe, outfits, plans and conversations are removed from '
                'this device. This can’t be undone.',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.s20),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: 'Cancel',
                      variant: AppButtonVariant.secondary,
                      size: AppButtonSize.medium,
                      onPressed: () => Navigator.of(d).pop(false),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s10),
                  Expanded(
                    child: AppButton(
                      label: 'Delete',
                      size: AppButtonSize.medium,
                      onPressed: () => Navigator.of(d).pop(true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (ok ?? false) await cubit.deleteAccount();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightScreenOverlay,
      child: BlocConsumer<AccountCubit, AccountState>(
        listenWhen: (previous, current) =>
            previous.status != current.status ||
            (current.message != null && previous.message != current.message),
        listener: (context, state) {
          if (state.status == AccountStatus.saved) {
            context.pop();
          } else if (state.status == AccountStatus.deleted) {
            context.go(AppRoutes.onboarding);
          } else if (state.message != null) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message!)));
            context.read<AccountCubit>().clearMessage();
          }
        },
        builder: (context, state) {
          final cubit = context.read<AccountCubit>();
          final user = state.user;
          if (state.status == AccountStatus.loading) return const Scaffold();
          final provider = user?.provider ?? AuthProvider.email;
          return Scaffold(
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  const AppTopBar(title: 'Account'),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.s20,
                        AppSpacing.s8,
                        AppSpacing.s20,
                        AppSpacing.s32,
                      ),
                      children: [
                        Center(
                          child: UserAvatar(
                            initials: state.initials,
                            photoPath: state.photoPath,
                            size: 72,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s8),
                        Center(
                          child: GestureDetector(
                            onTap: () => _changePhoto(context),
                            child: Text(
                              'Change photo',
                              style: AppTextStyles.labelMedium.copyWith(
                                color: AppColors.textAccent,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s16),
                        AppTextField(
                          label: 'Full name',
                          leadingIcon: AppIcons.user,
                          initialValue: state.fullName,
                          errorText: state.nameError,
                          textCapitalization: TextCapitalization.words,
                          onChanged: cubit.nameChanged,
                        ),
                        const SizedBox(height: AppSpacing.s16),
                        AppTextField(
                          label: 'Email',
                          leadingIcon: AppIcons.mail,
                          initialValue: state.email,
                          errorText: state.emailError,
                          keyboardType: TextInputType.emailAddress,
                          onChanged: cubit.emailChanged,
                        ),
                        const SizedBox(height: AppSpacing.s16),
                        AppTextField(
                          label: 'Phone (optional)',
                          hint: 'Add a phone number',
                          leadingIcon: AppIcons.message,
                          initialValue: state.phone,
                          keyboardType: TextInputType.phone,
                          onChanged: cubit.phoneChanged,
                        ),
                        const SizedBox(height: AppSpacing.s24),
                        SettingsList(
                          title: 'Security & data',
                          rows: [
                            SettingsRow(
                              icon: AppIcons.lock,
                              title: 'Password',
                              value: provider == AuthProvider.email
                                  ? 'Change'
                                  : 'Not used',
                              onTap: provider != AuthProvider.email
                                  ? null
                                  : () => ScaffoldMessenger.of(context)
                                        .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Password changes need the account backend.',
                                            ),
                                          ),
                                        ),
                            ),
                            SettingsRow(
                              icon: AppIcons.apple,
                              title: 'Sign in with Apple',
                              value: provider == AuthProvider.apple
                                  ? 'Connected'
                                  : 'Off',
                            ),
                            SettingsRow(
                              icon: AppIcons.google,
                              title: 'Sign in with Google',
                              value: provider == AuthProvider.google
                                  ? 'Connected'
                                  : 'Off',
                            ),
                            SettingsRow(
                              icon: AppIcons.upload,
                              title: 'Export my data',
                              onTap: () => _export(context),
                            ),
                            SettingsRow(
                              icon: AppIcons.trash,
                              title: 'Delete account',
                              destructive: true,
                              onTap: () => _confirmDelete(context),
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
                  label: 'Save changes',
                  isLoading: state.status == AccountStatus.saving,
                  onPressed: cubit.save,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/coming_soon_screen.dart';
import '../cubit/profile_cubit.dart';

/// Placeholder Profile tab.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileCubit, ProfileState>(
      listenWhen: (previous, current) => current.signedOut,
      listener: (context, state) => context.go(AppRoutes.welcome),
      builder: (context, state) {
        final user = state.user;
        return ComingSoonScreen(
          title: 'Profile',
          message: user == null
              ? 'Favorites and profile settings are built in a later step.'
              : 'Signed in as ${user.fullName} (${user.email}). Favorites and '
                  'profile settings are built in a later step.',
          footer: AppButton(
            label: 'Sign out',
            variant: AppButtonVariant.secondary,
            onPressed: context.read<ProfileCubit>().signOut,
          ),
        );
      },
    );
  }
}

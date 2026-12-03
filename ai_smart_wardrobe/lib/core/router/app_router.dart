import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/cubit/sign_in_cubit.dart';
import '../../features/auth/presentation/cubit/sign_up_cubit.dart';
import '../../features/auth/presentation/screens/sign_in_screen.dart';
import '../../features/auth/presentation/screens/sign_up_screen.dart';
import '../../features/auth/presentation/screens/welcome_screen.dart';
import '../../features/home/presentation/cubit/home_cubit.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/onboarding/presentation/cubit/onboarding_cubit.dart';
import '../../features/onboarding/presentation/cubit/splash_cubit.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/onboarding/presentation/screens/splash_screen.dart';
import '../../features/setup/presentation/cubit/setup_cubit.dart';
import '../../features/setup/presentation/screens/setup_colors_screen.dart';
import '../../features/setup/presentation/screens/setup_first_upload_screen.dart';
import '../../features/setup/presentation/screens/setup_location_screen.dart';
import '../../features/setup/presentation/screens/setup_style_screen.dart';
import '../../features/profile/presentation/cubit/profile_cubit.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/wardrobe/presentation/cubit/add_item_cubit.dart';
import '../../features/wardrobe/presentation/cubit/clothing_detail_cubit.dart';
import '../../features/wardrobe/presentation/cubit/item_form_cubit.dart';
import '../../features/wardrobe/presentation/cubit/wardrobe_cubit.dart';
import '../../features/wardrobe/presentation/screens/ai_analysis_screen.dart';
import '../../features/wardrobe/presentation/screens/camera_screen.dart';
import '../../features/wardrobe/presentation/screens/clothing_detail_screen.dart';
import '../../features/wardrobe/presentation/screens/item_form_screen.dart';
import '../../features/wardrobe/presentation/screens/review_details_screen.dart';
import '../../features/wardrobe/presentation/screens/wardrobe_screen.dart';
import '../di/injection_container.dart';
import '../widgets/coming_soon_screen.dart';
import '../widgets/main_shell.dart';
import 'app_routes.dart';

/// Every route provides its own cubit; the four setup steps share one
/// [SetupCubit] through a [ShellRoute] so choices survive Back / Continue.
final _rootNavigatorKey = GlobalKey<NavigatorState>();

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: AppRoutes.splash,
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => BlocProvider(
        create: (_) => sl<SplashCubit>()..start(),
        child: const SplashScreen(),
      ),
    ),
    GoRoute(
      path: AppRoutes.onboarding,
      builder: (context, state) => BlocProvider(
        create: (_) => sl<OnboardingCubit>()..loadPages(),
        child: const OnboardingScreen(),
      ),
    ),
    GoRoute(
      path: AppRoutes.welcome,
      builder: (context, state) => BlocProvider(
        create: (_) => sl<SignInCubit>(),
        child: const WelcomeScreen(),
      ),
    ),
    GoRoute(
      path: AppRoutes.signIn,
      builder: (context, state) => BlocProvider(
        create: (_) => sl<SignInCubit>(),
        child: const SignInScreen(),
      ),
    ),
    GoRoute(
      path: AppRoutes.signUp,
      builder: (context, state) => BlocProvider(
        create: (_) => sl<SignUpCubit>(),
        child: const SignUpScreen(),
      ),
    ),
    ShellRoute(
      builder: (context, state, child) => BlocProvider(
        create: (_) => sl<SetupCubit>()..load(),
        child: child,
      ),
      routes: [
        GoRoute(
          path: AppRoutes.setupStyle,
          builder: (context, state) => const SetupStyleScreen(),
        ),
        GoRoute(
          path: AppRoutes.setupColors,
          builder: (context, state) => const SetupColorsScreen(),
        ),
        GoRoute(
          path: AppRoutes.setupLocation,
          builder: (context, state) => const SetupLocationScreen(),
        ),
        GoRoute(
          path: AppRoutes.setupUpload,
          builder: (context, state) => const SetupFirstUploadScreen(),
        ),
      ],
    ),
    // Add-item flow: one AddItemCubit shared by camera → analysis → review.
    ShellRoute(
      builder: (context, state, child) => BlocProvider(
        create: (_) => sl<AddItemCubit>(),
        child: child,
      ),
      routes: [
        GoRoute(
          path: AppRoutes.addCamera,
          builder: (context, state) => const CameraScreen(),
        ),
        GoRoute(
          path: AppRoutes.addAnalysis,
          builder: (context, state) =>
              AiAnalysisScreen(photo: state.extra as Uint8List?),
        ),
        GoRoute(
          path: AppRoutes.addReview,
          builder: (context, state) => const ReviewDetailsScreen(),
        ),
        GoRoute(
          path: AppRoutes.addDetails,
          builder: (context, state) => BlocProvider(
            create: (context) {
              final cubit = sl<ItemFormCubit>(param1: ItemFormMode.review);
              final draft = context.read<AddItemCubit>().state.draft;
              draft == null ? cubit.startEmpty() : cubit.startFrom(draft);
              return cubit;
            },
            child: const ItemFormScreen(),
          ),
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.addManual,
      builder: (context, state) => BlocProvider(
        create: (_) =>
            sl<ItemFormCubit>(param1: ItemFormMode.manual)..startEmpty(),
        child: const ItemFormScreen(),
      ),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          MainShell(navigationShell: navigationShell),
      branches: [
        _tab(
          AppRoutes.home,
          (_) => BlocProvider(
            create: (_) => sl<HomeCubit>()..load(),
            child: const HomeScreen(),
          ),
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.wardrobe,
              builder: (context, state) => BlocProvider(
                create: (_) => sl<WardrobeCubit>()..load(),
                child: const WardrobeScreen(),
              ),
              routes: [
                // Detail and edit cover the tab bar.
                GoRoute(
                  path: 'item/:id',
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (context, state) {
                    final id = state.pathParameters['id']!;
                    return BlocProvider(
                      create: (_) => sl<ClothingDetailCubit>(param1: id)..load(),
                      child: const ClothingDetailScreen(),
                    );
                  },
                  routes: [
                    GoRoute(
                      path: 'edit',
                      parentNavigatorKey: _rootNavigatorKey,
                      builder: (context, state) => BlocProvider(
                        create: (_) =>
                            sl<ItemFormCubit>(param1: ItemFormMode.edit)
                              ..loadItem(state.pathParameters['id']!),
                        child: const ItemFormScreen(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        _tab(
          AppRoutes.stylist,
          (_) => const ComingSoonScreen(
            title: 'AI Stylist',
            message: 'Chat with your stylist arrives in a later step.',
          ),
        ),
        _tab(
          AppRoutes.planner,
          (_) => const ComingSoonScreen(
            title: 'Planner',
            message: 'Plan outfits for your calendar in a later step.',
          ),
        ),
        _tab(
          AppRoutes.profile,
          (_) => BlocProvider(
            create: (_) => sl<ProfileCubit>()..load(),
            child: const ProfileScreen(),
          ),
        ),
      ],
    ),
  ],
);

StatefulShellBranch _tab(String path, WidgetBuilder builder) =>
    StatefulShellBranch(
      routes: [
        GoRoute(path: path, builder: (context, state) => builder(context)),
      ],
    );

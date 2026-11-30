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
import '../di/injection_container.dart';
import 'app_routes.dart';

/// Every route provides its own cubit; the four setup steps share one
/// [SetupCubit] through a [ShellRoute] so choices survive Back / Continue.
final GoRouter appRouter = GoRouter(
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
    GoRoute(
      path: AppRoutes.home,
      builder: (context, state) => BlocProvider(
        create: (_) => sl<HomeCubit>()..load(),
        child: const HomeScreen(),
      ),
    ),
  ],
);

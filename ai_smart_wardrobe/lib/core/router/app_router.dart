import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/cubit/sign_in_cubit.dart';
import '../../features/auth/presentation/cubit/sign_up_cubit.dart';
import '../../features/auth/presentation/screens/sign_in_screen.dart';
import '../../features/auth/presentation/screens/sign_up_screen.dart';
import '../../features/auth/presentation/screens/welcome_screen.dart';
import '../../features/favorites/presentation/cubit/favorites_cubit.dart';
import '../../features/favorites/presentation/screens/favorites_screen.dart';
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
import '../../features/outfits/domain/entities/occasion.dart';
import '../../features/outfits/domain/entities/outfit_entity.dart';
import '../../features/planner/presentation/cubit/create_event_cubit.dart';
import '../../features/planner/presentation/cubit/event_detail_cubit.dart';
import '../../features/planner/presentation/cubit/planner_cubit.dart';
import '../../features/planner/presentation/screens/create_event_screen.dart';
import '../../features/planner/presentation/screens/event_detail_screen.dart';
import '../../features/planner/presentation/screens/planned_outfits_screen.dart';
import '../../features/planner/presentation/screens/planner_screen.dart';
import '../../features/profile/presentation/cubit/account_cubit.dart';
import '../../features/profile/presentation/cubit/profile_cubit.dart';
import '../../features/profile/presentation/cubit/settings_cubits.dart';
import '../../features/profile/presentation/screens/account_screen.dart';
import '../../features/profile/presentation/screens/notifications_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/profile/presentation/screens/style_preferences_screen.dart';
import '../../features/profile/presentation/screens/weather_location_screen.dart';
import '../../features/recommendations/presentation/cubit/recommendation_cubit.dart';
import '../../features/recommendations/presentation/screens/alternatives_screen.dart';
import '../../features/recommendations/presentation/screens/generating_screen.dart';
import '../../features/recommendations/presentation/screens/incomplete_outfit_screen.dart';
import '../../features/recommendations/presentation/screens/recommendation_result_screen.dart';
import '../../features/recommendations/presentation/screens/style_occasion_screen.dart';
import '../../features/stylist/presentation/cubit/stylist_cubit.dart';
import '../../features/stylist/presentation/screens/conversation_history_screen.dart';
import '../../features/stylist/presentation/screens/stylist_screen.dart';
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
    // 05 · Style an occasion: one RecommendationCubit from the occasion
    // picker to the result. `/style/result` can also be opened directly with
    // an OutfitEntity as `extra` (Home, Favorites, Stylist).
    ShellRoute(
      builder: (context, state, child) => BlocProvider(
        create: (_) => sl<RecommendationCubit>()
          ..init(
            occasion: Occasion.values
                .where((o) => o.name == state.uri.queryParameters['occasion'])
                .firstOrNull,
          ),
        child: child,
      ),
      routes: [
        GoRoute(
          path: AppRoutes.style,
          builder: (context, state) => const StyleOccasionScreen(),
        ),
        GoRoute(
          path: AppRoutes.styleGenerating,
          builder: (context, state) => const GeneratingScreen(),
        ),
        GoRoute(
          path: AppRoutes.styleResult,
          builder: (context, state) => _OpenOutfit(
            outfit: state.extra is OutfitEntity ? state.extra! as OutfitEntity : null,
            child: const RecommendationResultScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.styleAlternatives,
          builder: (context, state) => const AlternativesScreen(),
        ),
        GoRoute(
          path: AppRoutes.styleIncomplete,
          builder: (context, state) => const IncompleteOutfitScreen(),
        ),
      ],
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
        // 06 · AI Stylist: chat and history share one StylistCubit.
        StatefulShellBranch(
          routes: [
            ShellRoute(
              builder: (context, state, child) => BlocProvider(
                create: (_) => sl<StylistCubit>()..load(),
                child: child,
              ),
              routes: [
                GoRoute(
                  path: AppRoutes.stylist,
                  builder: (context, state) => const StylistScreen(),
                ),
                GoRoute(
                  path: AppRoutes.stylistHistory,
                  builder: (context, state) => const ConversationHistoryScreen(),
                ),
              ],
            ),
          ],
        ),
        // 07 · Planner
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.planner,
              builder: (context, state) => BlocProvider(
                create: (_) => sl<PlannerCubit>()..load(),
                child: const PlannerScreen(),
              ),
              routes: [
                GoRoute(
                  path: 'new',
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (context, state) => BlocProvider(
                    create: (_) => sl<CreateEventCubit>(
                      param1: DateTime.tryParse(
                        state.uri.queryParameters['date'] ?? '',
                      ),
                    ),
                    child: const CreateEventScreen(),
                  ),
                ),
                GoRoute(
                  path: 'event/:id',
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (context, state) => BlocProvider(
                    create: (_) => sl<EventDetailCubit>(
                      param1: state.pathParameters['id']!,
                    )..load(),
                    child: const EventDetailScreen(),
                  ),
                ),
                GoRoute(
                  path: 'planned',
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (context, state) => BlocProvider(
                    create: (_) => sl<PlannerCubit>()..load(),
                    child: PlannedOutfitsScreen(
                      justPlannedId: state.uri.queryParameters['planned'],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        // 08 · Profile; Favorites stays inside the tab.
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.profile,
              builder: (context, state) => BlocProvider(
                create: (_) => sl<ProfileCubit>()..load(),
                child: const ProfileScreen(),
              ),
              routes: [
                GoRoute(
                  path: 'favorites',
                  builder: (context, state) => BlocProvider(
                    create: (_) =>
                        sl<FavoritesCubit>(param1: LibraryTab.saved)..load(),
                    child: const FavoritesScreen(),
                  ),
                ),
                GoRoute(
                  path: 'history',
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (context, state) => BlocProvider(
                    create: (_) =>
                        sl<FavoritesCubit>(param1: LibraryTab.history)..load(),
                    child: const FavoritesScreen(standalone: true),
                  ),
                ),
                GoRoute(
                  path: 'style',
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (context, state) => BlocProvider(
                    create: (_) => sl<StylePreferencesCubit>()..load(),
                    child: const StylePreferencesScreen(),
                  ),
                ),
                GoRoute(
                  path: 'notifications',
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (context, state) => BlocProvider(
                    create: (_) => sl<NotificationsCubit>()..load(),
                    child: const NotificationsScreen(),
                  ),
                ),
                GoRoute(
                  path: 'weather',
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (context, state) => BlocProvider(
                    create: (_) => sl<WeatherLocationCubit>()..load(),
                    child: const WeatherLocationScreen(),
                  ),
                ),
                GoRoute(
                  path: 'account',
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (context, state) => BlocProvider(
                    create: (_) => sl<AccountCubit>()..load(),
                    child: const AccountScreen(),
                  ),
                ),
              ],
            ),
          ],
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

/// Shows an outfit made elsewhere in the recommendation result screen.
class _OpenOutfit extends StatefulWidget {
  const _OpenOutfit({required this.outfit, required this.child});

  final OutfitEntity? outfit;
  final Widget child;

  @override
  State<_OpenOutfit> createState() => _OpenOutfitState();
}

class _OpenOutfitState extends State<_OpenOutfit> {
  @override
  void initState() {
    super.initState();
    final outfit = widget.outfit;
    final cubit = context.read<RecommendationCubit>();
    if (outfit != null && cubit.state.outfit?.id != outfit.id) {
      cubit.openOutfit(outfit);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

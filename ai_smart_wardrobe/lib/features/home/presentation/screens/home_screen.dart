import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/option_list.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../planner/presentation/widgets/event_card.dart';
import '../../../wardrobe/presentation/widgets/add_item_sheet.dart';
import '../cubit/home_cubit.dart';
import '../widgets/first_run_card.dart';
import '../widgets/home_header.dart';
import '../widgets/quick_access_row.dart';
import '../widgets/restyling_card.dart';
import '../widgets/todays_outfit_card.dart';

/// 03 · Home Dashboard (Today, Finding another look, New suggestion,
/// First run).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  /// Opens a screen that may change what Home shows, then refreshes.
  Future<void> _push(BuildContext context, String route, {Object? extra}) async {
    await context.push(route, extra: extra);
    if (context.mounted) await context.read<HomeCubit>().refresh();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightScreenOverlay,
      child: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          final cubit = context.read<HomeCubit>();
          void addClothes() => showAddItemSheet(context);

          return SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s20,
                AppSpacing.s6,
                AppSpacing.s20,
                AppSpacing.s32,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  HomeHeader(
                    firstName: state.user?.firstName,
                    weather: state.weather,
                    unit: state.unit,
                    onNotifications: () => _push(context, AppRoutes.notifications),
                    onAvatar: () => context.go(AppRoutes.profile),
                  ),
                  const SizedBox(height: 18),
                  ..._body(context, state, cubit, addClothes),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _body(
    BuildContext context,
    HomeState state,
    HomeCubit cubit,
    VoidCallback addClothes,
  ) {
    switch (state.status) {
      case HomeStatus.loading:
        return const [
          SizedBox(
            height: 320,
            child: Center(
              child: CircularProgressIndicator(color: AppColors.accentDefault),
            ),
          ),
        ];
      case HomeStatus.firstRun:
        return [
          FirstRunCard(
            items: state.wardrobe,
            target: HomeState.piecesToUnlock,
            onAddClothes: addClothes,
          ),
          const SizedBox(height: AppSpacing.s24),
          Text('While you’re here', style: AppTextStyles.titleMedium),
          const SizedBox(height: AppSpacing.s12),
          OptionList(
            items: [
              OptionItem(
                icon: AppIcons.palette,
                title: 'Style profile',
                subtitle: state.styleNames.isEmpty
                    ? 'Pick the styles you like'
                    : state.styleNames.join(' · '),
                trailing: state.styleNames.isEmpty ? null : 'Done',
                onTap: () => _push(context, AppRoutes.stylePreferences),
              ),
              OptionItem(
                icon: AppIcons.calendar,
                title: 'Plan an upcoming event',
                subtitle: 'Outfits are ready once you have 5 pieces',
                onTap: () => context.go(AppRoutes.planner),
              ),
            ],
          ),
        ];
      case HomeStatus.incomplete:
        return [
          FirstRunCard(
            items: state.wardrobe,
            target: HomeState.piecesToUnlock,
            onAddClothes: addClothes,
            footnote: state.message,
          ),
        ];
      case HomeStatus.ready:
      case HomeStatus.restyling:
        return [
          if (state.status == HomeStatus.restyling || state.outfit == null)
            RestylingCard(
              step: state.restyleStep,
              rainChance: state.weather?.rainChance ?? 0,
            )
          else
            TodaysOutfitCard(
              outfit: state.outfit!,
              isNewSuggestion: state.isNewSuggestion,
              onTryAnother: cubit.tryAnother,
              onStyleOccasion: () => context.push(AppRoutes.style),
              onAddPiece: addClothes,
              onOpen: () =>
                  context.push(AppRoutes.styleResult, extra: state.outfit),
            ),
          const SizedBox(height: AppSpacing.s16),
          QuickAccessRow(
            itemCount: state.wardrobe.length,
            newCount: state.newThisWeek,
            onWardrobe: () => context.go(AppRoutes.wardrobe),
            onStylist: () => context.go(AppRoutes.stylist),
          ),
          const SizedBox(height: AppSpacing.s24),
          SectionHeader(
            title: 'Upcoming occasions',
            action: state.upcoming.isEmpty ? 'Plan one' : 'See all',
            onAction: () => context.go(AppRoutes.planner),
          ),
          const SizedBox(height: AppSpacing.s12),
          if (state.upcoming.isEmpty)
            OptionList(
              items: [
                OptionItem(
                  icon: AppIcons.calendar,
                  title: 'Nothing planned yet',
                  subtitle: 'Add a dinner, meeting or trip and get an outfit',
                  onTap: () => context.go(AppRoutes.planner),
                ),
              ],
            )
          else
            for (final e in state.upcoming.take(3)) ...[
              EventCard(
                event: e,
                onTap: () => context.push(AppRoutes.event(e.id)),
              ),
              const SizedBox(height: AppSpacing.s10),
            ],
        ];
    }
  }
}

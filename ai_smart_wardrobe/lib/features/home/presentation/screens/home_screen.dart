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

  void _soon(BuildContext context, String what) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$what arrives in a later step.')));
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
                    onNotifications: () => _soon(context, 'Notifications'),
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
                onTap: () => _soon(context, 'Editing your style profile'),
              ),
              OptionItem(
                icon: AppIcons.calendar,
                title: 'Connect your calendar',
                subtitle: 'Plan outfits for upcoming events',
                onTap: () => _soon(context, 'Calendar sync'),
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
              onStyleOccasion: () => _soon(context, 'Style an occasion'),
              onAddPiece: addClothes,
            ),
          const SizedBox(height: AppSpacing.s16),
          QuickAccessRow(
            itemCount: state.wardrobe.length,
            newCount: state.newThisWeek,
            onWardrobe: () => context.go(AppRoutes.wardrobe),
            onStylist: () => context.go(AppRoutes.stylist),
          ),
        ];
    }
  }
}

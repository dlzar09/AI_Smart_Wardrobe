import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/item_image.dart';
import '../../../outfits/domain/entities/outfit_entity.dart';
import '../../../wardrobe/domain/entities/clothing_item_entity.dart';

/// A filter chip on the "Add a piece" sheet.
class PieceFilter {
  const PieceFilter(this.label, this.matches);

  final String label;
  final bool Function(ClothingItemEntity) matches;
}

/// Shared body of "Replace top" and "Add a piece": horizontally scrolling
/// cards ranked by match, an explanation line and a confirm button.
/// Resolves to the chosen piece, or `null`.
Future<ClothingItemEntity?> showPiecePickerSheet({
  required BuildContext context,
  required String title,
  required String subtitle,
  required List<ScoredItem> options,
  required int currentScore,
  required String Function(ClothingItemEntity) actionLabel,
  List<PieceFilter> filters = const [],
}) {
  return showAppBottomSheet<ClothingItemEntity>(
    context: context,
    title: title,
    builder: (_) => _PickerBody(
      subtitle: subtitle,
      options: options,
      currentScore: currentScore,
      actionLabel: actionLabel,
      filters: filters,
    ),
  );
}

class _PickerBody extends StatefulWidget {
  const _PickerBody({
    required this.subtitle,
    required this.options,
    required this.currentScore,
    required this.actionLabel,
    required this.filters,
  });

  final String subtitle;
  final List<ScoredItem> options;
  final int currentScore;
  final String Function(ClothingItemEntity) actionLabel;
  final List<PieceFilter> filters;

  @override
  State<_PickerBody> createState() => _PickerBodyState();
}

class _PickerBodyState extends State<_PickerBody> {
  late int _filter = widget.filters.isEmpty
      ? -1
      : widget.filters.indexWhere(
          (f) => widget.options.any((o) => f.matches(o.item)),
        );
  ScoredItem? _selected;

  List<ScoredItem> get _visible => _filter < 0
      ? widget.options
      : widget.options
          .where((o) => widget.filters[_filter].matches(o.item))
          .toList();

  @override
  void initState() {
    super.initState();
    final visible = _visible;
    _selected = visible.where((o) => o.isCurrent).firstOrNull ??
        visible.firstOrNull;
  }

  String _caption(ScoredItem option, ScoredItem? best) {
    if (option.isCurrent) return 'Current · ${option.score}%';
    if (best != null && option.item.id == best.item.id) {
      return 'Best ${widget.filters.isEmpty ? 'swap' : 'fit'} · '
          '${option.score}%';
    }
    final diff = option.score - widget.currentScore;
    return widget.filters.isEmpty
        ? '${option.score}%'
        : diff >= 0
            ? 'Keeps ${option.score}%'
            : '${option.score}% · $diff';
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visible;
    final best = visible.where((o) => !o.isCurrent).firstOrNull;
    final selected = _selected;
    final canConfirm = selected != null && !selected.isCurrent;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
          child: Text(
            widget.subtitle,
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
          ),
        ),
        if (widget.filters.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s12),
          SizedBox(
            height: 32,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
              itemCount: widget.filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.s8),
              itemBuilder: (context, i) => AppChip(
                label: widget.filters[i].label,
                selected: i == _filter,
                onTap: () => setState(() {
                  _filter = i;
                  _selected = _visible.firstOrNull;
                }),
              ),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.s16),
        SizedBox(
          height: 236,
          child: visible.isEmpty
              ? Center(
                  child: Text(
                    'Nothing in your wardrobe fits here yet.',
                    style: AppTextStyles.bodyMedium
                        .copyWith(color: AppColors.textSecondary),
                  ),
                )
              : ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
                  itemCount: visible.length,
                  separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.s12),
                  itemBuilder: (context, i) {
                    final option = visible[i];
                    final isSelected = option.item.id == selected?.item.id;
                    return GestureDetector(
                      onTap: () => setState(() => _selected = option),
                      child: SizedBox(
                        width: 150,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 150),
                                    decoration: BoxDecoration(
                                      borderRadius:
                                          BorderRadius.circular(AppRadius.lg),
                                      border: Border.all(
                                        color: isSelected
                                            ? AppColors.borderStrong
                                            : Colors.transparent,
                                        width: 2,
                                      ),
                                    ),
                                    padding: const EdgeInsets.all(2),
                                    child: ItemImage(
                                      option.item.imagePath,
                                      borderRadius:
                                          BorderRadius.circular(AppRadius.lg - 3),
                                    ),
                                  ),
                                  if (isSelected)
                                    Positioned(
                                      top: 10,
                                      left: 10,
                                      child: Container(
                                        width: 26,
                                        height: 26,
                                        alignment: Alignment.center,
                                        decoration: const BoxDecoration(
                                          color: AppColors.actionPrimary,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const AppIcon(
                                          AppIcons.check,
                                          size: 14,
                                          color: AppColors.iconInverse,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s8),
                            Text(
                              option.item.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodyMedium,
                            ),
                            Text(
                              _caption(option, best),
                              style: AppTextStyles.caption
                                  .copyWith(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
        if (selected != null) ...[
          const SizedBox(height: AppSpacing.s12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
            child: Row(
              children: [
                const AppIcon(AppIcons.info, size: 16, color: AppColors.iconSecondary),
                const SizedBox(width: AppSpacing.s8),
                Expanded(
                  child: Text(
                    selected.isCurrent
                        ? 'This is what you’re wearing now — pick another to swap.'
                        : 'Your match goes from ${widget.currentScore}% to '
                            '${selected.score}%.',
                    style: AppTextStyles.caption
                        .copyWith(color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.s16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
          child: AppButton(
            label: canConfirm ? widget.actionLabel(selected.item) : 'Choose a piece',
            onPressed:
                canConfirm ? () => Navigator.of(context).pop(selected.item) : null,
          ),
        ),
      ],
    );
  }
}

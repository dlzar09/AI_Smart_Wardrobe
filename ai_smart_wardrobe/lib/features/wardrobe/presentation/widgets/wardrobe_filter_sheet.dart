import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/segmented_control.dart';
import '../../../../core/widgets/swatch_button.dart';
import '../../domain/entities/clothing_colors.dart';
import '../../domain/entities/clothing_item_entity.dart';
import '../../domain/entities/wardrobe_filter.dart';

/// Opens the Filters sheet; resolves to the new filter, or `null` if closed.
Future<WardrobeFilter?> showWardrobeFilterSheet({
  required BuildContext context,
  required WardrobeFilter current,
  required List<ClothingItemEntity> items,
}) {
  return showAppBottomSheet<WardrobeFilter>(
    context: context,
    title: 'Filters',
    builder: (_) => _FilterSheetBody(initial: current, items: items),
  );
}

class _FilterSheetBody extends StatefulWidget {
  const _FilterSheetBody({required this.initial, required this.items});

  final WardrobeFilter initial;
  final List<ClothingItemEntity> items;

  @override
  State<_FilterSheetBody> createState() => _FilterSheetBodyState();
}

class _FilterSheetBodyState extends State<_FilterSheetBody> {
  late WardrobeFilter _filter = widget.initial;

  List<String> get _colors {
    final inUse =
        widget.items.map((i) => i.colorName).whereType<String>().toSet();
    return ClothingColors.palette.keys.where(inUse.contains).toList();
  }

  Set<T> _toggle<T>(Set<T> set, T value) =>
      set.contains(value) ? ({...set}..remove(value)) : {...set, value};

  @override
  Widget build(BuildContext context) {
    final count = _filter.apply(widget.items).length;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _Title('Category'),
                Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s8,
                  children: [
                    AppChip(
                      label: 'All',
                      size: AppChipSize.medium,
                      selected: _filter.categories.isEmpty,
                      onTap: () => setState(
                        () => _filter = _filter.copyWith(categories: {}),
                      ),
                    ),
                    for (final c in ClothingCategory.values)
                      AppChip(
                        label: c.label,
                        size: AppChipSize.medium,
                        selected: _filter.categories.contains(c),
                        onTap: () => setState(
                          () => _filter = _filter.copyWith(
                            categories: _toggle(_filter.categories, c),
                          ),
                        ),
                      ),
                  ],
                ),
                const _Title('Color'),
                Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s12,
                  children: [
                    for (final name in _colors)
                      SwatchButton(
                        name: name,
                        argb: ClothingColors.palette[name]!,
                        selected: _filter.colors.contains(name),
                        onTap: () => setState(
                          () => _filter = _filter.copyWith(
                            colors: _toggle(_filter.colors, name),
                          ),
                        ),
                      ),
                  ],
                ),
                const _Title('Season'),
                Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s8,
                  children: [
                    for (final s in Season.values)
                      AppChip(
                        label: s.label,
                        size: AppChipSize.medium,
                        selected: _filter.seasons.contains(s),
                        onTap: () => setState(
                          () => _filter = _filter.copyWith(
                            seasons: _toggle(_filter.seasons, s),
                          ),
                        ),
                      ),
                  ],
                ),
                const _Title('Sort by'),
                SegmentedControl<WardrobeSort>(
                  segments: [for (final s in WardrobeSort.values) (s, s.label)],
                  selected: _filter.sort,
                  onChanged: (sort) =>
                      setState(() => _filter = _filter.copyWith(sort: sort)),
                ),
                const SizedBox(height: AppSpacing.s20),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
          child: Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Reset',
                  variant: AppButtonVariant.secondary,
                  onPressed: () => setState(
                    () => _filter = WardrobeFilter(query: _filter.query),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: AppButton(
                  label: 'Show $count ${count == 1 ? 'item' : 'items'}',
                  onPressed: () => Navigator.of(context).pop(_filter),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s16, bottom: AppSpacing.s12),
      child: Text(text, style: AppTextStyles.titleSmall),
    );
  }
}

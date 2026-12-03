import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_icon.dart';

/// 48px search pill plus the round filter button (badge = active filters).
class WardrobeSearchBar extends StatefulWidget {
  const WardrobeSearchBar({
    super.key,
    required this.hint,
    required this.query,
    required this.onChanged,
    required this.onFilters,
    required this.activeFilters,
    this.autofocus = false,
    this.onTap,
    this.onMic,
  });

  final String hint;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onFilters;
  final int activeFilters;
  final bool autofocus;

  /// When set the field is read-only and tapping it calls this (overview).
  final VoidCallback? onTap;

  /// Shows the mic button (overview only).
  final VoidCallback? onMic;

  @override
  State<WardrobeSearchBar> createState() => _WardrobeSearchBarState();
}

class _WardrobeSearchBarState extends State<WardrobeSearchBar> {
  late final _controller = TextEditingController(text: widget.query);

  @override
  void didUpdateWidget(WardrobeSearchBar old) {
    super.didUpdateWidget(old);
    if (widget.query != _controller.text) _controller.text = widget.query;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
            decoration: BoxDecoration(
              color: AppColors.actionSecondary,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Row(
              children: [
                const AppIcon(AppIcons.search, color: AppColors.iconSecondary),
                const SizedBox(width: AppSpacing.s10),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    autofocus: widget.autofocus,
                    readOnly: widget.onTap != null,
                    onTap: widget.onTap,
                    onChanged: widget.onChanged,
                    textInputAction: TextInputAction.search,
                    style: AppTextStyles.bodyLarge,
                    cursorColor: AppColors.accentDefault,
                    decoration: InputDecoration.collapsed(
                      hintText: widget.hint,
                      hintStyle: AppTextStyles.bodyLarge
                          .copyWith(color: AppColors.textTertiary),
                    ),
                  ),
                ),
                if (widget.onMic != null)
                  GestureDetector(
                    onTap: widget.onMic,
                    child: const AppIcon(
                      AppIcons.mic,
                      color: AppColors.iconSecondary,
                    ),
                  )
                else if (widget.query.isNotEmpty)
                  GestureDetector(
                    onTap: () => widget.onChanged(''),
                    child: const AppIcon(
                      AppIcons.close,
                      size: 18,
                      color: AppColors.iconSecondary,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.s12),
        Semantics(
          button: true,
          label: 'Filters',
          child: GestureDetector(
            onTap: widget.onFilters,
            child: SizedBox.square(
              dimension: 48,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.actionSecondary,
                      shape: BoxShape.circle,
                    ),
                    child: const AppIcon(AppIcons.sliders),
                  ),
                  if (widget.activeFilters > 0)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        width: 18,
                        height: 18,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.accentDefault,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.bgCanvas, width: 2),
                        ),
                        child: Text(
                          '${widget.activeFilters}',
                          style: AppTextStyles.labelSmall.copyWith(
                            fontSize: 9,
                            height: 1,
                            color: AppColors.textOnAccent,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

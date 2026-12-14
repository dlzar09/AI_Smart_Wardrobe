import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/match_score.dart';
import '../../../outfits/domain/entities/outfit_entity.dart';
import 'ai_insight.dart';
import 'outfit_board.dart';

/// "Today's Outfit" card: label, title, match score, photo board, the AI's
/// explanation, and the Try another / Style an occasion actions.
class TodaysOutfitCard extends StatelessWidget {
  const TodaysOutfitCard({
    super.key,
    required this.outfit,
    required this.isNewSuggestion,
    required this.onTryAnother,
    required this.onStyleOccasion,
    this.onAddPiece,
    this.onOpen,
  });

  final OutfitEntity outfit;
  final bool isNewSuggestion;
  final VoidCallback onTryAnother;
  final VoidCallback onStyleOccasion;
  final VoidCallback? onAddPiece;

  /// Opens the full result (breakdown, swaps, save).
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final label = isNewSuggestion ? 'New suggestion' : 'Today’s outfit';
    return OutfitCardFrame(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$label · ${outfit.context ?? outfit.occasion.label}'.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.overline
                          .copyWith(color: AppColors.textAccent),
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    Text(
                      outfit.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleLarge,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              MatchScore(value: outfit.score),
            ],
          ),
        ),
        GestureDetector(
          onTap: onOpen,
          child: OutfitBoard(items: outfit.items, onAdd: onAddPiece),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 2, 4, 0),
          child: AiInsight(text: outfit.explanation),
        ),
        Row(
          children: [
            AppButton(
              label: 'Try another',
              variant: AppButtonVariant.secondary,
              size: AppButtonSize.medium,
              fullWidth: false,
              onPressed: onTryAnother,
            ),
            const SizedBox(width: AppSpacing.s8),
            Expanded(
              child: AppButton(
                label: 'Style an occasion',
                variant: AppButtonVariant.accent,
                size: AppButtonSize.medium,
                onPressed: onStyleOccasion,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// White 28px-radius card with the medium elevation, children 12px apart.
class OutfitCardFrame extends StatelessWidget {
  const OutfitCardFrame({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s12),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: AppShadows.medium,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.s12),
            children[i],
          ],
        ],
      ),
    );
  }
}

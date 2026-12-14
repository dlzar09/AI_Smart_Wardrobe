import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/date_box.dart';
import '../../../../core/widgets/item_image.dart';
import '../../../outfits/domain/entities/occasion.dart';
import '../../domain/entities/event_entity.dart';

/// Event Card: date tile, name, time · place, dress code, and a peek at the
/// planned outfit — or a "Plan outfit" chip when nothing is planned.
class EventCard extends StatelessWidget {
  const EventCard({super.key, required this.event, required this.onTap});

  final EventEntity event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final code = event.dressCode == DressCode.notSure
        ? event.occasion.label
        : event.dressCode.label;
    final thumbs = event.outfit?.items.take(2).toList() ?? const [];
    return Material(
      color: AppColors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: const BorderSide(color: AppColors.borderSubtle),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s12),
          child: Row(
            children: [
              DateBox(date: event.start),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.labelLarge,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      event.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: AppSpacing.s4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentSubtle,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Text(
                        event.isPlanned ? code : 'Plan outfit',
                        style: AppTextStyles.labelSmall
                            .copyWith(color: AppColors.textAccent),
                      ),
                    ),
                  ],
                ),
              ),
              if (thumbs.isNotEmpty)
                SizedBox(
                  width: 64,
                  height: 60,
                  child: Stack(
                    children: [
                      for (var i = 0; i < thumbs.length; i++)
                        Positioned(
                          left: i * 24.0,
                          top: 4,
                          child: Container(
                            width: 40,
                            height: 52,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.bgSurface,
                                width: 2,
                              ),
                            ),
                            child: ItemImage(
                              thumbs[i].imagePath,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/option_list.dart';

/// "Add to wardrobe" sheet: camera, gallery, batch scan or manual entry.
/// Used from the Wardrobe tab and from Home.
Future<void> showAddItemSheet(BuildContext context) {
  return showAppBottomSheet<void>(
    context: context,
    title: 'Add to wardrobe',
    builder: (sheetContext) {
      void close() => Navigator.of(sheetContext).pop();
      return SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OptionList(
              items: [
                OptionItem(
                  icon: AppIcons.camera,
                  title: 'Take a photo',
                  subtitle: 'Best for one piece at a time',
                  onTap: () {
                    close();
                    context.push(AppRoutes.addCamera);
                  },
                ),
                OptionItem(
                  icon: AppIcons.image,
                  title: 'Choose from gallery',
                  subtitle: 'Pick a photo from your library',
                  onTap: () {
                    close();
                    pickFromGallery(context);
                  },
                ),
                OptionItem(
                  icon: AppIcons.scan,
                  title: 'Batch scan',
                  subtitle: 'Lay out several pieces — we’ll split them',
                  onTap: () {
                    close();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Batch scan needs the AI backend — '
                            'add pieces one at a time for now.'),
                      ),
                    );
                  },
                ),
                OptionItem(
                  icon: AppIcons.pencil,
                  title: 'Enter details manually',
                  subtitle: 'No photo needed — type name, category and color',
                  onTap: () {
                    close();
                    context.push(AppRoutes.addManual);
                  },
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s16),
            Container(
              padding: const EdgeInsets.all(AppSpacing.s16),
              decoration: BoxDecoration(
                color: AppColors.accentSubtle,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppIcon(
                    AppIcons.sparkles,
                    color: AppColors.accentDefault,
                  ),
                  const SizedBox(width: AppSpacing.s10),
                  Expanded(
                    child: Text(
                      'Tip: lay items flat on a plain surface in daylight for '
                      'the most accurate AI tags.',
                      style: AppTextStyles.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// Picks one photo from the library and starts the AI analysis.
Future<void> pickFromGallery(BuildContext context) async {
  final file = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: 1600,
    imageQuality: 85,
  );
  if (file == null || !context.mounted) return;
  final bytes = await file.readAsBytes();
  if (!context.mounted) return;
  context.push(AppRoutes.addAnalysis, extra: bytes);
}

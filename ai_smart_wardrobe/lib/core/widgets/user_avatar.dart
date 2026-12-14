import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import 'item_image.dart';

/// Avatar: the profile photo when there is one, otherwise initials on clay.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.initials,
    this.photoPath,
    this.size = 40,
  });

  final String initials;
  final String? photoPath;
  final double size;

  @override
  Widget build(BuildContext context) {
    final photo = photoPath;
    return SizedBox.square(
      dimension: size,
      child: photo != null && photo.isNotEmpty
          ? ItemImage(photo, borderRadius: BorderRadius.circular(size / 2))
          : Container(
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.accentSubtle,
                shape: BoxShape.circle,
              ),
              child: Text(
                initials.isEmpty ? '?' : initials,
                style: (size >= 64 ? AppTextStyles.titleLarge : AppTextStyles.labelLarge)
                    .copyWith(color: AppColors.textAccent, fontSize: size * 0.36),
              ),
            ),
    );
  }
}

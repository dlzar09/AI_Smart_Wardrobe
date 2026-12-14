import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/app_text_styles.dart';

/// "FRI / 27" tile used on event cards and the planner.
class DateBox extends StatelessWidget {
  const DateBox({super.key, required this.date, this.width = 52, this.height = 60});

  final DateTime date;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.bgSubtle,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            DateFormat('EEE').format(date).toUpperCase(),
            style: AppTextStyles.overline.copyWith(color: AppColors.textAccent),
          ),
          Text('${date.day}', style: AppTextStyles.titleLarge),
        ],
      ),
    );
  }
}

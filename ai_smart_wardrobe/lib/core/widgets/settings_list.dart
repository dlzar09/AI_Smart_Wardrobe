import 'package:flutter/material.dart';

import '../constants/app_assets.dart';
import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/app_text_styles.dart';
import 'app_icon.dart';
import 'app_switch.dart';

/// One row of a settings card: icon tile, title, optional subtitle, then a
/// switch, a value + chevron, or just a chevron.
class SettingsRow {
  const SettingsRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.value,
    this.toggle,
    this.onToggle,
    this.onTap,
    this.destructive = false,
  });

  final AppIcons icon;
  final String title;
  final String? subtitle;

  /// Right-aligned value ("7:30 AM", "Connected").
  final String? value;

  /// When set the row shows a switch.
  final bool? toggle;
  final ValueChanged<bool>? onToggle;
  final VoidCallback? onTap;

  /// Red icon and title ("Delete account", "Sign out").
  final bool destructive;
}

/// Grouped settings card (Notifications, Account, Profile lists).
class SettingsList extends StatelessWidget {
  const SettingsList({super.key, required this.rows, this.title});

  final List<SettingsRow> rows;

  /// Overline above the card ("STYLING", "SECURITY & DATA").
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s10),
            child: Text(
              title!.toUpperCase(),
              style:
                  AppTextStyles.overline.copyWith(color: AppColors.textSecondary),
            ),
          ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.bgSurface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.borderSubtle),
          ),
          clipBehavior: Clip.antiAlias,
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              children: [
                for (var i = 0; i < rows.length; i++) ...[
                  if (i > 0)
                    const Divider(height: 1, color: AppColors.borderSubtle),
                  _Row(row: rows[i]),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.row});

  final SettingsRow row;

  @override
  Widget build(BuildContext context) {
    final color = row.destructive ? AppColors.statusError : AppColors.textPrimary;
    final hasToggle = row.toggle != null;
    return InkWell(
      onTap: hasToggle
          ? () => row.onToggle?.call(!row.toggle!)
          : row.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s12,
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: row.destructive
                    ? AppColors.statusError.withValues(alpha: 0.1)
                    : AppColors.bgSubtle,
                borderRadius: BorderRadius.circular(10),
              ),
              child: AppIcon(
                row.icon,
                color: row.destructive ? AppColors.statusError : AppColors.iconPrimary,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    row.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyLarge.copyWith(color: color),
                  ),
                  if (row.subtitle != null) ...[
                    const SizedBox(height: AppSpacing.s2),
                    Text(
                      row.subtitle!,
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            if (hasToggle)
              AppSwitch(value: row.toggle!, onChanged: row.onToggle)
            else ...[
              if (row.value != null) ...[
                Text(
                  row.value!,
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(width: AppSpacing.s8),
              ],
              if (!row.destructive && row.onTap != null)
                const AppIcon(
                  AppIcons.chevronRight,
                  size: 16,
                  color: AppColors.iconSecondary,
                ),
            ],
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/item_image.dart';
import '../../domain/entities/conversation_entity.dart';
import '../cubit/stylist_cubit.dart';

/// 06 · 04 Stylist — Conversation History
class ConversationHistoryScreen extends StatefulWidget {
  const ConversationHistoryScreen({super.key});

  @override
  State<ConversationHistoryScreen> createState() =>
      _ConversationHistoryScreenState();
}

class _ConversationHistoryScreenState extends State<ConversationHistoryScreen> {
  String _query = '';

  List<(String, List<ConversationEntity>)> _groups(List<ConversationEntity> all) {
    final q = _query.toLowerCase();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final groups = <String, List<ConversationEntity>>{};
    for (final c in all) {
      if (q.isNotEmpty &&
          !c.title.toLowerCase().contains(q) &&
          !c.preview.toLowerCase().contains(q)) {
        continue;
      }
      final day = DateTime(c.updatedAt.year, c.updatedAt.month, c.updatedAt.day);
      final label = day == today
          ? 'Today'
          : day == today.subtract(const Duration(days: 1))
              ? 'Yesterday'
              : 'Earlier';
      groups.putIfAbsent(label, () => []).add(c);
    }
    return [for (final e in groups.entries) (e.key, e.value)];
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightScreenOverlay,
      child: BlocBuilder<StylistCubit, StylistState>(
        builder: (context, state) {
          final cubit = context.read<StylistCubit>();
          final groups = _groups(state.conversations);
          return SafeArea(
            bottom: false,
            child: Column(
              children: [
                AppTopBar(
                  title: 'Conversations',
                  onBack: () => context.go(AppRoutes.stylist),
                  action: IconButton(
                    tooltip: 'New chat',
                    padding: EdgeInsets.zero,
                    onPressed: () {
                      cubit.newChat();
                      context.go(AppRoutes.stylist);
                    },
                    icon: const AppIcon(AppIcons.plus),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s20,
                    AppSpacing.s4,
                    AppSpacing.s20,
                    AppSpacing.s8,
                  ),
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
                            onChanged: (v) => setState(() => _query = v),
                            style: AppTextStyles.bodyLarge,
                            decoration: InputDecoration.collapsed(
                              hintText: 'Search conversations',
                              hintStyle: AppTextStyles.bodyLarge
                                  .copyWith(color: AppColors.textTertiary),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: groups.isEmpty
                      ? Center(
                          child: Text(
                            state.conversations.isEmpty
                                ? 'No conversations yet.'
                                : 'Nothing matches.',
                            style: AppTextStyles.bodyMedium
                                .copyWith(color: AppColors.textSecondary),
                          ),
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.s20,
                            AppSpacing.s12,
                            AppSpacing.s20,
                            AppSpacing.s24,
                          ),
                          children: [
                            for (final (label, items) in groups) ...[
                              Text(
                                label.toUpperCase(),
                                style: AppTextStyles.overline
                                    .copyWith(color: AppColors.textSecondary),
                              ),
                              for (var i = 0; i < items.length; i++) ...[
                                _Row(
                                  conversation: items[i],
                                  onTap: () {
                                    cubit.open(items[i].id);
                                    context.go(AppRoutes.stylist);
                                  },
                                ),
                                if (i < items.length - 1)
                                  const Divider(
                                    height: 1,
                                    color: AppColors.borderSubtle,
                                  ),
                              ],
                              const SizedBox(height: AppSpacing.s16),
                            ],
                          ],
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.conversation, required this.onTap});

  final ConversationEntity conversation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final thumbs = conversation.lastOutfit?.items.take(2).toList() ?? const [];
    final today = DateUtils.isSameDay(conversation.updatedAt, DateTime.now());
    final yesterday = DateUtils.isSameDay(
      conversation.updatedAt,
      DateTime.now().subtract(const Duration(days: 1)),
    );
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            SizedBox(
              width: 60,
              height: 50,
              child: thumbs.isEmpty
                  ? Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.accentSubtle,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: const AppIcon(
                        AppIcons.sparkles,
                        color: AppColors.accentDefault,
                      ),
                    )
                  : Stack(
                      children: [
                        for (var i = 0; i < thumbs.length; i++)
                          Positioned(
                            left: i * 22.0,
                            child: Container(
                              width: 38,
                              height: 50,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.bgCanvas, width: 2),
                              ),
                              child: ItemImage(
                                thumbs[i].imagePath,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    conversation.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.titleSmall,
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  Text(
                    conversation.preview,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            Text(
              today || yesterday
                  ? DateFormat.jm().format(conversation.updatedAt)
                  : DateFormat('d MMM').format(conversation.updatedAt),
              style: AppTextStyles.caption.copyWith(color: AppColors.textTertiary),
            ),
          ],
        ),
      ),
    );
  }
}

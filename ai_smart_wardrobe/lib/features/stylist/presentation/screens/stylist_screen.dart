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
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/round_icon_button.dart';
import '../../../outfits/presentation/widgets/outfit_summary_card.dart';
import '../../../wardrobe/presentation/widgets/add_item_sheet.dart';
import '../../domain/entities/conversation_entity.dart';
import '../cubit/stylist_cubit.dart';
import '../widgets/chat_widgets.dart';

/// 06 · AI Stylist: New Chat, Conversation and Thinking.
class StylistScreen extends StatefulWidget {
  const StylistScreen({super.key});

  @override
  State<StylistScreen> createState() => _StylistScreenState();
}

class _StylistScreenState extends State<StylistScreen> {
  final _scroll = ScrollController();

  static const _prompts = [
    'I have a date tonight. What should I wear?',
    'What should I wear tomorrow?',
    'I have a meeting at 9 AM.',
    'Pack for 3 days in Lisbon',
  ];

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _toBottom() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.animateTo(
            _scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          );
        }
      });

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightScreenOverlay,
      child: BlocConsumer<StylistCubit, StylistState>(
        listenWhen: (previous, current) =>
            previous.conversation?.messages.length !=
                current.conversation?.messages.length ||
            previous.thinking != current.thinking ||
            (current.message != null && previous.message != current.message),
        listener: (context, state) {
          if (state.message != null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message!)));
            context.read<StylistCubit>().clearMessage();
          }
          _toBottom();
        },
        builder: (context, state) {
          final cubit = context.read<StylistCubit>();
          return SafeArea(
            bottom: false,
            child: Column(
              children: [
                if (state.isNewChat)
                  Expanded(child: _NewChat(state: state, prompts: _prompts))
                else ...[
                  _ChatHeader(pieces: state.pieces, onBack: cubit.newChat),
                  Expanded(child: _Conversation(state: state, scroll: _scroll)),
                ],
                if (!state.isNewChat && !state.thinking)
                  _QuickReplies(
                    replies: state.conversation?.messages.lastOrNull?.quickReplies ??
                        const [],
                    onTap: cubit.send,
                  ),
                ChatComposer(
                  enabled: !state.thinking,
                  onSend: cubit.send,
                  onCamera: () => showAddItemSheet(context),
                  onMic: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Voice input arrives later.')),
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

class _NewChat extends StatelessWidget {
  const _NewChat({required this.state, required this.prompts});

  final StylistState state;
  final List<String> prompts;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StylistCubit>();
    final w = state.weather;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s20,
        AppSpacing.s8,
        AppSpacing.s20,
        AppSpacing.s20,
      ),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'YOUR AI STYLIST',
                    style: AppTextStyles.overline
                        .copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  Text('Stylist', style: AppTextStyles.displayMedium),
                ],
              ),
            ),
            RoundIconButton(
              icon: AppIcons.history,
              label: 'Conversations',
              onTap: () => context.go(AppRoutes.stylistHistory),
            ),
            const SizedBox(width: AppSpacing.s8),
            RoundIconButton(icon: AppIcons.plus, label: 'New chat', onTap: cubit.newChat),
          ],
        ),
        const SizedBox(height: AppSpacing.s24),
        const Align(
          alignment: Alignment.centerLeft,
          child: StylistAvatar(size: 64),
        ),
        const SizedBox(height: AppSpacing.s20),
        Text(
          state.firstName == null
              ? 'What are we dressing for?'
              : 'Hi ${state.firstName}, what are we dressing for?',
          style: AppTextStyles.displayMedium,
        ),
        const SizedBox(height: AppSpacing.s10),
        Text(
          'I know your ${state.pieces} pieces, today’s forecast and your plans '
          'this week.',
          style: AppTextStyles.bodyLarge.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.s12),
        Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s8,
          children: [
            if (w != null)
              _ContextChip(
                icon: w.condition.icon,
                label: '${w.temperature}° · ${w.condition.label}',
              ),
            _ContextChip(
              icon: AppIcons.calendar,
              label:
                  '${state.eventsThisWeek} ${state.eventsThisWeek == 1 ? 'event' : 'events'} this week',
            ),
            _ContextChip(
              icon: AppIcons.shirt,
              label: '${state.pieces} pieces',
              accent: true,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s24),
        Text(
          'TRY ASKING',
          style: AppTextStyles.overline.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.s10),
        for (final p in prompts) ...[
          Align(
            alignment: Alignment.centerLeft,
            child: SuggestedPrompt(text: p, onTap: () => cubit.send(p)),
          ),
          const SizedBox(height: AppSpacing.s10),
        ],
      ],
    );
  }
}

class _ContextChip extends StatelessWidget {
  const _ContextChip({required this.icon, required this.label, this.accent = false});

  final AppIcons icon;
  final String label;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final color = accent ? AppColors.textAccent : AppColors.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: accent ? AppColors.accentSubtle : AppColors.bgSubtle,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(icon, size: 14, color: color),
          const SizedBox(width: AppSpacing.s4),
          Text(label, style: AppTextStyles.caption.copyWith(color: color)),
        ],
      ),
    );
  }
}

class _ChatHeader extends StatelessWidget {
  const _ChatHeader({required this.pieces, required this.onBack});

  final int pieces;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.borderSubtle)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s8,
          AppSpacing.s6,
          AppSpacing.s12,
          AppSpacing.s10,
        ),
        child: Row(
          children: [
            AppBackButton(onPressed: onBack),
            const SizedBox(width: AppSpacing.s4),
            const StylistAvatar(size: 36),
            const SizedBox(width: AppSpacing.s10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Stylist', style: AppTextStyles.titleSmall),
                  Text(
                    'Knows your $pieces pieces · online',
                    style: AppTextStyles.caption
                        .copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Conversations',
              onPressed: () => context.go(AppRoutes.stylistHistory),
              icon: const AppIcon(AppIcons.history),
            ),
          ],
        ),
      ),
    );
  }
}

class _Conversation extends StatelessWidget {
  const _Conversation({required this.state, required this.scroll});

  final StylistState state;
  final ScrollController scroll;

  @override
  Widget build(BuildContext context) {
    final messages = state.conversation?.messages ?? const <MessageEntity>[];
    final first = messages.firstOrNull?.sentAt ?? DateTime.now();
    final pending = state.pendingText;
    final day = DateUtils.isSameDay(first, DateTime.now())
        ? 'Today'
        : DateFormat('d MMM').format(first);
    return ListView(
      controller: scroll,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s16,
        AppSpacing.s12,
        AppSpacing.s16,
        AppSpacing.s16,
      ),
      children: [
        Center(
          child: Text(
            '$day · ${DateFormat.jm().format(first)}',
            style: AppTextStyles.caption.copyWith(color: AppColors.textTertiary),
          ),
        ),
        const SizedBox(height: AppSpacing.s12),
        for (final m in messages) ...[
          _MessageView(message: m),
          const SizedBox(height: AppSpacing.s12),
        ],
        if (pending != null) ...[
          ChatBubble(text: pending, fromUser: true),
          const SizedBox(height: AppSpacing.s12),
        ],
        if (state.thinking)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const StylistAvatar(),
              const SizedBox(width: AppSpacing.s10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const TypingIndicator(),
                    const SizedBox(height: AppSpacing.s8),
                    Row(
                      children: [
                        const AppIcon(
                          AppIcons.cloudSun,
                          size: 14,
                          color: AppColors.iconSecondary,
                        ),
                        const SizedBox(width: AppSpacing.s6),
                        Text(
                          state.thinkingLine,
                          style: AppTextStyles.caption
                              .copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    const _SkeletonCard(),
                  ],
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _MessageView extends StatelessWidget {
  const _MessageView({required this.message});

  final MessageEntity message;

  @override
  Widget build(BuildContext context) {
    if (message.role == MessageRole.user) {
      return ChatBubble(text: message.text, fromUser: true);
    }
    final outfit = message.outfit;
    void open() => context.push(AppRoutes.styleResult, extra: outfit);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const StylistAvatar(),
        const SizedBox(width: AppSpacing.s10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ChatBubble(text: message.text, fromUser: false),
              if (outfit != null) ...[
                const SizedBox(height: AppSpacing.s10),
                OutfitSummaryCard(
                  outfit: outfit,
                  subtitle: '${outfit.occasion.label} · ${outfit.items.length} pieces'
                      '${outfit.context == null ? '' : ' · ${outfit.context}'}',
                  primaryLabel: 'View outfit',
                  onPrimary: open,
                  secondaryLabel: 'Swap items',
                  onSecondary: open,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickReplies extends StatelessWidget {
  const _QuickReplies({required this.replies, required this.onTap});

  final List<String> replies;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    if (replies.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        itemCount: replies.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.s8),
        itemBuilder: (_, i) => AppChip(
          label: replies[i],
          selected: false,
          onTap: () => onTap(replies[i]),
        ),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    Widget bar(double width) => Container(
          width: width,
          height: 10,
          decoration: BoxDecoration(
            color: AppColors.bgMuted,
            borderRadius: BorderRadius.circular(5),
          ),
        );
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.bgMuted,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              bar(60),
              const SizedBox(height: 8),
              bar(150),
              const SizedBox(height: 8),
              bar(100),
            ],
          ),
        ],
      ),
    );
  }
}

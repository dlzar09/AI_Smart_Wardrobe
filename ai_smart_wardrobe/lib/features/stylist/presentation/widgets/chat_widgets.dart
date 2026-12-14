import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_icon.dart';

/// Small clay sparkle avatar next to stylist messages.
class StylistAvatar extends StatelessWidget {
  const StylistAvatar({super.key, this.size = 28});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.accentSubtle,
        shape: BoxShape.circle,
      ),
      child: AppIcon(
        AppIcons.sparkles,
        size: size * 0.55,
        color: AppColors.accentDefault,
      ),
    );
  }
}

/// User bubble (ink, right) or stylist bubble (white, left).
class ChatBubble extends StatelessWidget {
  const ChatBubble({super.key, required this.text, required this.fromUser});

  final String text;
  final bool fromUser;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: fromUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.72,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: fromUser ? AppColors.bgInverse : AppColors.bgSurface,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(AppRadius.lg),
              topRight: const Radius.circular(AppRadius.lg),
              bottomLeft: Radius.circular(fromUser ? AppRadius.lg : 6),
              bottomRight: Radius.circular(fromUser ? 6 : AppRadius.lg),
            ),
            border: fromUser ? null : Border.all(color: AppColors.borderSubtle),
          ),
          child: Text(
            text,
            style: AppTextStyles.bodyMedium.copyWith(
              color: fromUser ? AppColors.textInverse : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Typing Indicator: three dots that pulse in turn.
class TypingIndicator extends StatefulWidget {
  const TypingIndicator({super.key});

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(width: 5),
              Opacity(
                opacity: (1 - ((_controller.value * 3 - i) % 3).abs().clamp(0, 1))
                        .clamp(0.35, 1)
                        .toDouble(),
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.textSecondary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Suggested Prompt pill with a clay sparkle.
class SuggestedPrompt extends StatelessWidget {
  const SuggestedPrompt({super.key, required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.bgSurface,
      shape: const StadiumBorder(side: BorderSide(color: AppColors.borderDefault)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppIcon(AppIcons.sparkles, size: 16, color: AppColors.accentDefault),
              const SizedBox(width: AppSpacing.s8),
              Flexible(child: Text(text, style: AppTextStyles.bodyMedium)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Composer: camera, text field with mic, round send button.
class ChatComposer extends StatefulWidget {
  const ChatComposer({
    super.key,
    required this.onSend,
    required this.onCamera,
    required this.onMic,
    this.enabled = true,
  });

  final ValueChanged<String> onSend;
  final VoidCallback onCamera;
  final VoidCallback onMic;
  final bool enabled;

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!widget.enabled || _controller.text.trim().isEmpty) return;
    widget.onSend(_controller.text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final canSend = widget.enabled && _controller.text.trim().isNotEmpty;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.bgCanvas,
        border: Border(top: BorderSide(color: AppColors.borderSubtle)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Row(
          children: [
            _Circle(
              icon: AppIcons.camera,
              label: 'Add a photo',
              background: AppColors.actionSecondary,
              color: AppColors.iconPrimary,
              onTap: widget.onCamera,
            ),
            const SizedBox(width: AppSpacing.s8),
            Expanded(
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
                decoration: BoxDecoration(
                  color: AppColors.actionSecondary,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _submit(),
                        style: AppTextStyles.bodyMedium,
                        cursorColor: AppColors.accentDefault,
                        decoration: InputDecoration.collapsed(
                          hintText: 'Ask your stylist anything…',
                          hintStyle: AppTextStyles.bodyMedium
                              .copyWith(color: AppColors.textTertiary),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: widget.onMic,
                      child: const AppIcon(AppIcons.mic, color: AppColors.iconSecondary),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            _Circle(
              icon: AppIcons.arrowUp,
              label: 'Send',
              background: canSend ? AppColors.actionPrimary : AppColors.actionSecondary,
              color: canSend ? AppColors.iconInverse : AppColors.textTertiary,
              onTap: canSend ? _submit : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle({
    required this.icon,
    required this.label,
    required this.background,
    required this.color,
    required this.onTap,
  });

  final AppIcons icon;
  final String label;
  final Color background;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: background, shape: BoxShape.circle),
          child: AppIcon(icon, color: color),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_assets.dart';
import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/app_text_styles.dart';
import 'app_icon.dart';

/// Text Field component: label, 52px field with leading icon, optional
/// trailing icon and helper text. Focus shows a 1.5px ink border; errors
/// show a red border *and* a helper message (never color alone).
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.hint,
    this.leadingIcon,
    this.helperText,
    this.errorText,
    this.isPassword = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.textCapitalization = TextCapitalization.none,
    this.onChanged,
    this.onSubmitted,
    this.initialValue,
    this.autofocus = false,
  });

  final String label;
  final String? hint;
  final AppIcons? leadingIcon;
  final String? helperText;
  final String? errorText;
  final bool isPassword;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final TextCapitalization textCapitalization;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// Prefills the field (edit forms).
  final String? initialValue;

  /// Focus (and open the keyboard) as soon as the field appears.
  final bool autofocus;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  final _focusNode = FocusNode();
  late final _controller = TextEditingController(text: widget.initialValue);
  bool _obscured = true;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() => setState(() {}));
  }

  /// A tap on the box focuses the field. If it is already focused (Android
  /// Back hid the keyboard but kept focus), ask for the keyboard again.
  void _onBoxTap() {
    if (_focusNode.hasFocus) {
      SystemChannels.textInput.invokeMethod<void>('TextInput.show');
    } else {
      _focusNode.requestFocus();
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.errorText != null;
    final focused = _focusNode.hasFocus;
    final borderColor = hasError
        ? AppColors.statusError
        : focused
        ? AppColors.borderStrong
        : AppColors.borderDefault;
    final helper = widget.errorText ?? widget.helperText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: AppTextStyles.labelMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.s8),
        TextFieldTapRegion(
          child: GestureDetector(
            onTap: _onBoxTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
              decoration: BoxDecoration(
                color: AppColors.bgSurface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: borderColor,
                  width: focused || hasError ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  if (widget.leadingIcon != null) ...[
                    AppIcon(widget.leadingIcon!),
                    const SizedBox(width: AppSpacing.s12),
                  ],
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      autofocus: widget.autofocus,
                      // Tapping anywhere outside the field closes the keyboard.
                      onTapOutside: (_) => _focusNode.unfocus(),
                      // Keep the field clear of the action bar above the keyboard.
                      scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 140),
                      obscureText: widget.isPassword && _obscured,
                      obscuringCharacter: '•',
                      keyboardType: widget.keyboardType,
                      textInputAction: widget.textInputAction,
                      autofillHints: widget.autofillHints,
                      textCapitalization: widget.textCapitalization,
                      onChanged: widget.onChanged,
                      onSubmitted: widget.onSubmitted,
                      style: AppTextStyles.bodyLarge,
                      cursorColor: AppColors.accentDefault,
                      cursorWidth: 1.5,
                      decoration: InputDecoration.collapsed(
                        hintText: widget.hint,
                        hintStyle: AppTextStyles.bodyLarge.copyWith(
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ),
                  ),
                  if (widget.isPassword) ...[
                    const SizedBox(width: AppSpacing.s12),
                    Semantics(
                      button: true,
                      label: _obscured ? 'Show password' : 'Hide password',
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => setState(() => _obscured = !_obscured),
                        child: AppIcon(
                          _obscured ? AppIcons.eye : AppIcons.eyeOff,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        if (helper != null) ...[
          const SizedBox(height: AppSpacing.s8),
          Text(
            helper,
            style: AppTextStyles.caption.copyWith(
              color: hasError ? AppColors.statusError : AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}

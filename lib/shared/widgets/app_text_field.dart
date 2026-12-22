import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../bruno/password_privacy.dart';

enum AppTextFieldStyle {
  /// Gray (light) / dark-gray (dark) fill — auth screens.
  neutral,

  /// Secondary-pink fill — add subject / add task.
  pink,
}

/// Label above a pill-shaped filled field. Password fields get a show/hide
/// eye button and report [PasswordFieldState] changes (focus + hidden) so the
/// page can make Bruno cover his eyes.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.style = AppTextFieldStyle.neutral,
    this.isPassword = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.validator,
    this.onSubmitted,
    this.enabled = true,
    this.onPasswordStateChanged,
    this.errorText,
    this.onChanged,
    this.onLeave,
  });

  final String label;
  final TextEditingController? controller;
  final AppTextFieldStyle style;
  final bool isPassword;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;

  /// Password fields only: called when focus or show/hide changes.
  final ValueChanged<PasswordFieldState>? onPasswordStateChanged;

  /// Error shown under the field (live validation). `null` = no error.
  final String? errorText;
  final ValueChanged<String>? onChanged;

  /// Called when the field loses focus.
  final VoidCallback? onLeave;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscured = widget.isPassword;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChange)
      ..dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (!_focusNode.hasFocus) widget.onLeave?.call();
    _report();
  }

  void _report() {
    if (!widget.isPassword) return;
    widget.onPasswordStateChanged?.call(
      PasswordFieldState(focused: _focusNode.hasFocus, obscured: _obscured),
    );
  }

  void _toggleObscured() {
    setState(() => _obscured = !_obscured);
    _report();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    final fill = switch (widget.style) {
      AppTextFieldStyle.neutral => palette.fieldFill,
      AppTextFieldStyle.pink => palette.inputFill,
    };
    final textColor = widget.style == AppTextFieldStyle.pink
        ? AppColors.dark
        : theme.colorScheme.onSurface;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: AppSpacing.md),
          child: Text(widget.label, style: theme.textTheme.bodyLarge),
        ),
        AppSpacing.gapXxs,
        TextFormField(
          controller: widget.controller,
          focusNode: _focusNode,
          enabled: widget.enabled,
          obscureText: _obscured,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          autofillHints: widget.autofillHints,
          validator: widget.validator,
          onFieldSubmitted: widget.onSubmitted,
          onChanged: widget.onChanged,
          style: theme.textTheme.bodyLarge?.copyWith(color: textColor),
          cursorColor: theme.colorScheme.primary,
          decoration: InputDecoration(
            fillColor: fill,
            errorText: widget.errorText,
            errorMaxLines: 2,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            border: _border(),
            enabledBorder: _border(),
            disabledBorder: _border(),
            focusedBorder: _border(theme.colorScheme.primary),
            errorBorder: _border(theme.colorScheme.error),
            focusedErrorBorder: _border(theme.colorScheme.error),
            suffixIcon: widget.isPassword
                ? _eyeButton(palette.textSecondary)
                : null,
          ),
        ),
      ],
    );
  }

  Widget _eyeButton(Color color) => IconButton(
    tooltip: _obscured ? AppStrings.showPassword : AppStrings.hidePassword,
    icon: Icon(
      _obscured ? Icons.visibility_outlined : Icons.visibility_off_outlined,
      color: color,
    ),
    onPressed: _toggleObscured,
  );

  static OutlineInputBorder _border([Color? color]) => OutlineInputBorder(
    borderRadius: AppRadius.pillAll,
    borderSide: color == null
        ? BorderSide.none
        : BorderSide(color: color, width: 1.5),
  );
}

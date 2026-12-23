import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../bruno/password_privacy.dart';
import 'field_peek.dart';

export 'field_peek.dart';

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
    this.peek,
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

  /// Drawn behind the field box, peeking over its top edge (see [FieldPeek]).
  final FieldPeek? peek;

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

    final peek = widget.peek;
    final field = TextFormField(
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
      // When focused, also scroll the peeking widget above into view.
      scrollPadding: EdgeInsets.fromLTRB(
        _scrollPadding,
        _scrollPadding + (peek?.aboveField ?? 0),
        _scrollPadding,
        _scrollPadding,
      ),
      style: theme.textTheme.bodyLarge?.copyWith(color: textColor),
      cursorColor: theme.colorScheme.primary,
      decoration: InputDecoration(
        // Always opaque: a peeking widget hides behind the field box.
        filled: true,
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
    );

    final label = Text(widget.label, style: theme.textTheme.bodyLarge);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Room for the part of [peek] that rises above the label row.
        if (peek != null)
          SizedBox(height: math.max(0, peek.aboveField - _labelRow(context))),
        Padding(
          padding: const EdgeInsets.only(left: AppSpacing.md),
          child: label,
        ),
        AppSpacing.gapXxs,
        if (peek == null)
          field
        else
          Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: -peek.aboveField,
                right: peek.right,
                width: peek.size,
                height: peek.size,
                child: peek.child,
              ),
              field, // painted last: on top of the peeking widget
            ],
          ),
      ],
    );
  }

  static const double _scrollPadding = 20; // Flutter's default

  /// Height of the label + the gap under it, laid out like the [Text] above.
  double _labelRow(BuildContext context) {
    final painter = TextPainter(
      text: TextSpan(
        text: widget.label,
        style: DefaultTextStyle.of(context).style
            .merge(Theme.of(context).textTheme.bodyLarge),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final height = painter.height;
    painter.dispose();
    return height + AppSpacing.xxs;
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

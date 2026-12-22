import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

/// What a password field reports to the page.
class PasswordFieldState extends Equatable {
  const PasswordFieldState({required this.focused, required this.obscured});

  final bool focused;
  final bool obscured;

  /// THE rule: Bruno covers his eyes only while a password field is focused
  /// and its text is hidden.
  bool get coversEyes => focused && obscured;

  @override
  List<Object?> get props => [focused, obscured];
}

/// Collects the reports of every password field on a screen (create account
/// has two). `value` is true when the focused one wants Bruno's eyes covered.
/// Keyed per field, so the order of focus-lost / focus-gained events between
/// two fields doesn't matter.
class BrunoEyes extends ValueNotifier<bool> {
  BrunoEyes() : super(false);

  final Map<Object, PasswordFieldState> _fields = {};

  void report(Object field, PasswordFieldState state) {
    _fields[field] = state;
    value = _fields.values.any((s) => s.coversEyes);
  }
}

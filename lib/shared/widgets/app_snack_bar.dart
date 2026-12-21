import 'package:flutter/material.dart';

/// `context.showAppSnackBar('...', isError: true)` — one consistent snackbar.
extension AppSnackBarX on BuildContext {
  void showAppSnackBar(String message, {bool isError = false}) {
    final scheme = Theme.of(this).colorScheme;
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: isError ? TextStyle(color: scheme.onError) : null,
          ),
          backgroundColor: isError ? scheme.error : null,
        ),
      );
  }
}

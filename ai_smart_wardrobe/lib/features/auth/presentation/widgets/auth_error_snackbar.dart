import 'package:flutter/material.dart';

/// Shows an auth failure as a floating snackbar.
void showAuthError(BuildContext context, String? message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message ?? 'Something went wrong. Try again.')),
    );
}

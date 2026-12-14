import 'package:flutter/material.dart';

/// App-level transient feedback. Own one instance per MaterialApp.
class GlobalToast {
  final messengerKey = GlobalKey<ScaffoldMessengerState>();

  /// Call after a descendant Scaffold mounts, outside the build phase.
  bool show(
    String message, {
    Duration duration = const Duration(seconds: 2),
  }) {
    final messenger = messengerKey.currentState;
    if (messenger == null || message.trim().isEmpty) return false;

    dismiss();
    messenger.showSnackBar(
      SnackBar(
        content: Semantics(
          identifier: 'toast-message-$message',
          child: Text(message),
        ),
        behavior: SnackBarBehavior.floating,
        duration: duration,
      ),
    );
    return true;
  }

  void dismiss() {
    final messenger = messengerKey.currentState;
    messenger?.clearSnackBars();
    messenger?.removeCurrentSnackBar();
  }
}

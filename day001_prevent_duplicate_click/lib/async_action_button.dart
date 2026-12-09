import 'package:flutter/material.dart';

/// Prevents overlapping invocations of this button's async action.
class AsyncActionButton extends StatefulWidget {
  const AsyncActionButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.onError,
  });

  final Future<void> Function()? onPressed;
  final Widget child;
  final void Function(Object error, StackTrace stackTrace)? onError;

  @override
  State<AsyncActionButton> createState() => _AsyncActionButtonState();
}

class _AsyncActionButtonState extends State<AsyncActionButton> {
  bool _isRunning = false;

  Future<void> _handlePressed() async {
    final action = widget.onPressed;
    if (_isRunning || action == null) return;

    setState(() => _isRunning = true);
    try {
      await action();
    } catch (error, stackTrace) {
      final handler = mounted ? widget.onError : null;
      if (handler != null) {
        handler(error, stackTrace);
      } else {
        FlutterError.reportError(
          FlutterErrorDetails(exception: error, stack: stackTrace),
        );
      }
    } finally {
      if (mounted) setState(() => _isRunning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: _isRunning || widget.onPressed == null
          ? null
          : _handlePressed,
      child: _isRunning
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : widget.child,
    );
  }
}

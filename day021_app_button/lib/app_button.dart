import 'package:flutter/material.dart';

enum AppButtonVariant { primary, secondary, text }

/// A controlled button: the caller owns the business/loading state.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.loading = false,
    this.loadingLabel = 'Loading…',
    this.icon,
    this.fullWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool loading;
  final String loadingLabel;
  final IconData? icon;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final action = loading ? null : onPressed;
    const style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(64, 48)),
    );
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        else if (icon != null)
          Icon(icon, size: 18),
        if (loading || icon != null) const SizedBox(width: 8),
        Flexible(child: Text(loading ? loadingLabel : label)),
      ],
    );
    final button = switch (variant) {
      AppButtonVariant.primary =>
        FilledButton(onPressed: action, style: style, child: child),
      AppButtonVariant.secondary =>
        OutlinedButton(onPressed: action, style: style, child: child),
      AppButtonVariant.text =>
        TextButton(onPressed: action, style: style, child: child),
    };
    return SizedBox(width: fullWidth ? double.infinity : null, child: button);
  }
}

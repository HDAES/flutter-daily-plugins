import 'package:flutter/material.dart';

/// A reusable single-line form field. The caller owns the controller and
/// optional focus node. Validation and business rules stay with the caller.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.identifier,
    this.hint,
    this.prefixIcon,
    this.focusNode,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.password = false,
    this.clearable = true,
    this.enabled = true,
    this.readOnly = false,
  });

  final TextEditingController controller;
  final String label;
  final String? identifier;
  final String? hint;
  final IconData? prefixIcon;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final bool password;
  final bool clearable;
  final bool enabled;
  final bool readOnly;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _obscured = true;

  @override
  void didUpdateWidget(covariant AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.password != widget.password) _obscured = true;
  }

  Widget? _suffix() {
    if (!widget.enabled || widget.readOnly) return null;
    if (widget.password) {
      return Semantics(
        identifier: widget.identifier == null
            ? null
            : '${widget.identifier}-${_obscured ? 'hidden' : 'shown'}',
        child: IconButton(
          tooltip: _obscured ? 'Show password' : 'Hide password',
          icon: Icon(_obscured ? Icons.visibility : Icons.visibility_off),
          onPressed: () => setState(() => _obscured = !_obscured),
        ),
      );
    }
    if (!widget.clearable) return null;
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: widget.controller,
      builder: (context, value, _) {
        if (value.text.isEmpty) return const SizedBox.shrink();
        return Semantics(
          identifier: widget.identifier == null
              ? null
              : '${widget.identifier}-clear',
          child: IconButton(
            tooltip: 'Clear text',
            icon: const Icon(Icons.clear),
            onPressed: () {
              widget.controller.clear();
              // Programmatic controller changes do not fire onChanged.
              widget.onChanged?.call('');
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) => Semantics(
        identifier: widget.identifier,
        child: TextFormField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          enabled: widget.enabled,
          readOnly: widget.readOnly,
          obscureText: widget.password && _obscured,
          autocorrect: !widget.password,
          enableSuggestions: !widget.password,
          keyboardType: widget.keyboardType ??
              (widget.password
                  ? TextInputType.visiblePassword
                  : TextInputType.text),
          textInputAction: widget.textInputAction,
          validator: widget.validator,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onFieldSubmitted,
          decoration: InputDecoration(
            labelText: widget.label,
            hintText: widget.hint,
            prefixIcon:
                widget.prefixIcon == null ? null : Icon(widget.prefixIcon),
            suffixIcon: _suffix(),
            border: const OutlineInputBorder(),
          ),
        ),
      );
}

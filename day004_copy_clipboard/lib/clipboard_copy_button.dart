import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Copies text to the platform clipboard and reports the outcome.
class ClipboardCopyButton extends StatefulWidget {
  const ClipboardCopyButton({
    super.key,
    required this.text,
    this.onResult,
  });

  final String text;
  final ValueChanged<bool>? onResult;

  @override
  State<ClipboardCopyButton> createState() => _ClipboardCopyButtonState();
}

class _ClipboardCopyButtonState extends State<ClipboardCopyButton> {
  bool _copying = false;

  Future<void> _copy() async {
    if (_copying || widget.text.isEmpty) return;
    setState(() => _copying = true);
    var success = false;
    try {
      await Clipboard.setData(ClipboardData(text: widget.text));
      success = true;
    } catch (error) {
      debugPrint('Clipboard write failed: ${error.runtimeType}');
    } finally {
      if (mounted) setState(() => _copying = false);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(success ? '已复制 / Copied' : '复制失败 / Copy failed'),
      ));
    widget.onResult?.call(success);
  }

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: _copying || widget.text.isEmpty ? null : _copy,
      icon: const Icon(Icons.copy_rounded),
      label: Text(_copying ? '复制中…' : '一键复制 / Copy'),
    );
  }
}

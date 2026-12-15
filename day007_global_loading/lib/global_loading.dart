import 'package:flutter/material.dart';

/// Keep one instance for the app lifetime. Dispose only after outstanding
/// operations have finished.
class GlobalLoading extends ChangeNotifier {
  int _pending = 0;

  int get pending => _pending;
  bool get isLoading => _pending > 0;

  Future<T> run<T>(Future<T> Function() action) async {
    _pending++;
    notifyListeners();
    try {
      return await action();
    } finally {
      _pending--;
      notifyListeners();
    }
  }
}

/// Place above the Navigator using MaterialApp.builder.
class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({
    super.key,
    required this.controller,
    required this.child,
  });

  final GlobalLoading controller;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      child: child,
      builder: (context, content) {
        return Stack(
          fit: StackFit.expand,
          children: [
            ExcludeFocus(
              excluding: controller.isLoading,
              child: content!,
            ),
            if (controller.isLoading) ...[
              const ModalBarrier(
                dismissible: false,
                color: Colors.black54,
              ),
              Center(
                child: Semantics(
                  identifier: 'global-loading-overlay',
                  liveRegion: true,
                  label: 'Loading',
                  container: true,
                  child: const Material(
                    borderRadius: BorderRadius.all(Radius.circular(16)),
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 16),
                          Text('Loading...'),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

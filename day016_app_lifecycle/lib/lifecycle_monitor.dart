import 'package:flutter/widgets.dart';

/// Tracks real app lifecycle notifications until disposed.
class LifecycleMonitor extends ChangeNotifier {
  LifecycleMonitor({WidgetsBinding? binding}) {
    final source = binding ?? WidgetsBinding.instance;
    _state = source.lifecycleState ?? AppLifecycleState.detached;
    _history.add(_state);
    _listener = AppLifecycleListener(
      binding: source,
      onStateChange: _onStateChange,
    );
  }

  late final AppLifecycleListener _listener;
  late AppLifecycleState _state;
  final _history = <AppLifecycleState>[];
  int _resumeCount = 0;
  int _eventCount = 0;

  AppLifecycleState get state => _state;
  bool get isActive => _state == AppLifecycleState.resumed;
  int get resumeCount => _resumeCount;
  int get eventCount => _eventCount;
  List<AppLifecycleState> get history => List.unmodifiable(_history);

  void _onStateChange(AppLifecycleState next) {
    if (next == _state) return;
    _state = next;
    _eventCount++;
    if (isActive) _resumeCount++;
    _history.add(next);
    if (_history.length > 8) _history.removeAt(0);
    notifyListeners();
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }
}

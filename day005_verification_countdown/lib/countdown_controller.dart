import 'dart:async';

import 'package:flutter/foundation.dart';

/// UI cooldown only; the server must enforce its own resend limits.
class CountdownController extends ChangeNotifier {
  CountdownController({this.seconds = 60, DateTime Function()? now})
    : assert(seconds > 0),
      _now = now ?? DateTime.now;

  final int seconds;
  final DateTime Function() _now;
  Timer? _timer;
  DateTime? _deadline;
  int _remaining = 0;
  bool _disposed = false;

  int get remaining => _remaining;
  bool get isRunning => _deadline != null;

  /// Returns false if a cooldown is already active.
  bool start() {
    if (_disposed || isRunning) return false;
    _deadline = _now().add(Duration(seconds: seconds));
    _remaining = seconds;
    _timer = Timer.periodic(
      const Duration(milliseconds: 200),
      (_) => _tick(),
    );
    notifyListeners();
    return true;
  }

  void _tick() {
    final deadline = _deadline;
    if (_disposed || deadline == null) return;
    final ms = deadline.difference(_now()).inMilliseconds;
    final next = ms <= 0 ? 0 : (ms / 1000).ceil().clamp(0, seconds).toInt();
    if (next == 0) {
      _timer?.cancel();
      _timer = null;
      _deadline = null;
    }
    if (_remaining == next) return;
    _remaining = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _timer = null;
    _deadline = null;
    super.dispose();
  }
}

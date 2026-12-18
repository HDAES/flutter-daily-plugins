/// Allows an exit only on a second back attempt within [window].
/// Uses monotonic elapsed time; a clock can be injected for tests.
class DoubleBackExitGate {
  DoubleBackExitGate({
    this.window = const Duration(seconds: 2),
    Duration Function()? now,
  }) : assert(window > Duration.zero),
       _now = now ?? _monotonicClock();

  final Duration window;
  final Duration Function() _now;
  Duration? _lastBack;

  static Duration Function() _monotonicClock() {
    final watch = Stopwatch()..start();
    return () => watch.elapsed;
  }

  bool registerBack() {
    final now = _now();
    final last = _lastBack;
    if (last != null) {
      final elapsed = now - last;
      if (elapsed >= Duration.zero && elapsed < window) {
        reset();
        return true;
      }
    }
    _lastBack = now;
    return false;
  }

  void reset() => _lastBack = null;
}

import 'dart:async';

/// Use only when issuing the request again is safe.
/// A timeout stops waiting, but does not cancel the original work.
Future<T> requestWithRetry<T>(
  Future<T> Function() request, {
  int maxRetries = 2,
  Duration timeout = const Duration(seconds: 5),
  void Function(Duration delay)? onRetry,
}) async {
  if (maxRetries < 0) {
    throw ArgumentError.value(maxRetries, 'maxRetries');
  }
  if (timeout <= Duration.zero) {
    throw ArgumentError.value(timeout, 'timeout');
  }

  var delay = const Duration(milliseconds: 500);
  for (var attempt = 0; ; attempt++) {
    try {
      return await request().timeout(timeout);
    } on TimeoutException {
      if (attempt >= maxRetries) rethrow;
      onRetry?.call(delay);
      await Future<void>.delayed(delay);
      if (delay < const Duration(seconds: 8)) {
        delay *= 2;
      }
    }
  }
}

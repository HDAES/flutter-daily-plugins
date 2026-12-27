import 'dart:async';

import 'package:flutter/foundation.dart';

enum LinkStatus { unknown, offline, available }

abstract interface class NetworkSource {
  Future<LinkStatus> check();
  Stream<LinkStatus> get changes;
}

/// Observes link availability, not Internet or API reachability.
class NetworkMonitor extends ValueNotifier<LinkStatus> {
  NetworkMonitor(this._source) : super(LinkStatus.unknown) {
    _subscription = _source.changes.listen(
      _onChange,
      onError: (Object error, StackTrace stack) {
        _onChange(LinkStatus.unknown);
      },
    );
    unawaited(refresh());
  }

  final NetworkSource _source;
  late final StreamSubscription<LinkStatus> _subscription;
  int _generation = 0;
  bool _disposed = false;

  void _onChange(LinkStatus status) {
    if (_disposed) return;
    ++_generation;
    value = status;
  }

  Future<void> refresh() async {
    if (_disposed) return;
    final generation = ++_generation;
    LinkStatus result;
    try {
      result = await _source.check();
    } catch (_) {
      result = LinkStatus.unknown;
    }
    if (!_disposed && generation == _generation) {
      value = result;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    ++_generation;
    unawaited(_subscription.cancel());
    super.dispose();
  }
}

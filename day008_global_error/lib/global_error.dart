import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';

typedef ErrorReporter = void Function(
  Object error,
  StackTrace stack,
  String source,
);

/// Install once at startup, in the same zone as runApp.
void installGlobalErrorHandlers(ErrorReporter report) {
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    report(
      details.exception,
      details.stack ?? StackTrace.empty,
      'Flutter',
    );
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    report(error, stack, 'Async');
    return true;
  };
}

/// Run startup and application callbacks in a guarded Dart error zone.
/// Initialize the Flutter binding and call runApp inside [body].
void runWithErrorZone(ErrorReporter report, VoidCallback body) {
  runZonedGuarded<void>(
    body,
    (error, stack) => report(error, stack, 'Async'),
  );
}

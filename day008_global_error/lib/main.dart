import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'global_error.dart';

class ErrorLog extends ChangeNotifier {
  int count = 0;
  String source = 'None';

  void report(Object error, StackTrace stack, String origin) {
    debugPrint('[$origin] $error');
    debugPrintStack(stackTrace: stack);
    count++;
    source = origin;
    notifyListeners();
  }
}

final errorLog = ErrorLog();

void main() {
  runWithErrorZone(errorLog.report, () {
    WidgetsFlutterBinding.ensureInitialized();
    installGlobalErrorHandlers(errorLog.report);
    runApp(DemoApp(log: errorLog));
    if (const bool.fromEnvironment('DEMO_CAPTURE')) {
      SemanticsBinding.instance.ensureSemantics();
    }
  });
}

class DemoApp extends StatelessWidget {
  const DemoApp({super.key, required this.log});
  final ErrorLog log;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
      home: Scaffold(
        appBar: AppBar(title: const Text('Flutter Tips · Day 008')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ListenableBuilder(
              listenable: log,
              builder: (context, _) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.bug_report_outlined, size: 56),
                  const SizedBox(height: 16),
                  const Text('Global Error Handler',
                      style: TextStyle(fontSize: 26,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  const Text('Centralized error reporting'),
                  const SizedBox(height: 24),
                  Semantics(
                    identifier: 'error-count-${log.count}',
                    child: Text('Reported: ${log.count}'),
                  ),
                  Semantics(
                    identifier: 'error-source-${log.source}',
                    child: Text('Source: ${log.source}'),
                  ),
                  const SizedBox(height: 24),
                  Semantics(
                    identifier: 'framework-error',
                    child: FilledButton(
                      onPressed: () => FlutterError.reportError(
                        FlutterErrorDetails(
                          exception: StateError('Demo framework error'),
                          stack: StackTrace.current,
                        ),
                      ),
                      child: const Text('Report framework error'),
                    ),
                  ),
                  Semantics(
                    identifier: 'async-error',
                    child: OutlinedButton(
                      onPressed: () {
                        unawaited(Future<void>(() {
                          throw StateError('Demo async error');
                        }));
                      },
                      child: const Text('Trigger async error'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

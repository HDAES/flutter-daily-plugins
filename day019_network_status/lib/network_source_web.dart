import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'network_monitor.dart';

NetworkSource createNetworkSource() => BrowserNetworkSource();

class BrowserNetworkSource implements NetworkSource {
  LinkStatus _read() => web.window.navigator.onLine
      ? LinkStatus.available
      : LinkStatus.offline;

  @override
  Future<LinkStatus> check() async => _read();

  @override
  Stream<LinkStatus> get changes {
    late final StreamController<LinkStatus> controller;
    final callback = ((web.Event event) {
      controller.add(_read());
    }).toJS;
    controller = StreamController<LinkStatus>(
      onListen: () {
        web.window.addEventListener('online', callback);
        web.window.addEventListener('offline', callback);
      },
      onCancel: () {
        web.window.removeEventListener('online', callback);
        web.window.removeEventListener('offline', callback);
      },
    );
    return controller.stream;
  }
}

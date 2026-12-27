import 'package:connectivity_plus/connectivity_plus.dart';

import 'network_monitor.dart';

NetworkSource createNetworkSource() => NativeNetworkSource();

class NativeNetworkSource implements NetworkSource {
  final Connectivity _connectivity = Connectivity();

  LinkStatus _map(List<ConnectivityResult> results) {
    if (results.isEmpty) return LinkStatus.unknown;
    return results.any((result) => result != ConnectivityResult.none)
        ? LinkStatus.available
        : LinkStatus.offline;
  }

  @override
  Future<LinkStatus> check() async =>
      _map(await _connectivity.checkConnectivity());

  @override
  Stream<LinkStatus> get changes =>
      _connectivity.onConnectivityChanged.map(_map);
}

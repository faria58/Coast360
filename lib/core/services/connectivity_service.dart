import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:injectable/injectable.dart';

/// Tracks whether the device has a network interface up.
///
/// This answers "is there a connection", not "is the server reachable" — a
/// rural tower can report connected while nothing gets through. It is therefore
/// used to *trigger* a sync attempt and to colour the status chip, never to
/// decide whether the officer may save work. Saving is always allowed.
@lazySingleton
class ConnectivityService {
  ConnectivityService(this._connectivity) {
    _subscription = _connectivity.onConnectivityChanged.listen(_onChanged);
    unawaited(_prime());
  }

  final Connectivity _connectivity;

  final StreamController<bool> _controller = StreamController<bool>.broadcast();
  late final StreamSubscription<List<ConnectivityResult>> _subscription;

  bool _isOnline = false;

  bool get isOnline => _isOnline;

  /// Emits on every change. The sync engine listens here to drain the outbox
  /// when a connection returns.
  Stream<bool> get onStatusChanged => _controller.stream;

  /// Emits only the transitions from offline to online.
  Stream<void> get onReconnected =>
      _controller.stream.where((online) => online).map((_) {});

  Future<void> _prime() async {
    _onChanged(await _connectivity.checkConnectivity());
  }

  void _onChanged(List<ConnectivityResult> results) {
    final online = results.any((r) => r != ConnectivityResult.none);
    if (online == _isOnline) return;

    _isOnline = online;
    if (!_controller.isClosed) _controller.add(online);
  }

  @disposeMethod
  Future<void> dispose() async {
    await _subscription.cancel();
    await _controller.close();
  }
}

@module
abstract class ConnectivityModule {
  @lazySingleton
  Connectivity get connectivity => Connectivity();
}

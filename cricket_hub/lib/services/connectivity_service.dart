import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';

import 'internet_probe_stub.dart'
    if (dart.library.io) 'internet_probe_io.dart';

typedef NetworkCheck = Future<List<ConnectivityResult>> Function();
typedef InternetProbe = Future<bool> Function();

/// Knows whether the app can reach the internet.
///
/// CricketHub reads everything from Firebase, so without a connection most
/// screens would sit on a spinner forever. `NoInternetGate` listens to this
/// and covers the app with a "No internet" page until the connection is back.
///
/// Two rules keep it from getting in the way:
///  * a failure of the indicator itself (plugin missing, unexpected error) is
///    treated as "online" - only a real "no network" answer blocks the app;
///  * a screen that is built to work offline (ball-by-ball scoring) calls
///    [allowOffline] and is never covered.
class ConnectivityService extends ChangeNotifier with WidgetsBindingObserver {
  ConnectivityService({
    Stream<List<ConnectivityResult>>? changes,
    NetworkCheck? check,
    InternetProbe? probe,
    this.confirmAfter = const Duration(seconds: 2),
    this.retryEvery = const Duration(seconds: 5),
  })  : _changes = changes,
        _check = check,
        _probe = probe ?? canReachInternet;

  /// Switching from Wi-Fi to mobile data reports "no network" for a moment.
  /// The answer has to still be "offline" after this pause to count.
  final Duration confirmAfter;

  /// While offline, look again this often so the page clears by itself.
  final Duration retryEvery;

  Stream<List<ConnectivityResult>>? _changes;
  NetworkCheck? _check;
  final InternetProbe _probe;

  StreamSubscription<List<ConnectivityResult>>? _subscription;
  Timer? _retryTimer;
  final Set<Object> _offlineScreens = <Object>{};

  bool _online = true;
  bool _started = false;
  bool _disposed = false;
  int _run = 0;

  bool get isOnline => _online;

  /// True when the "No internet" page should cover the app.
  bool get blocksApp => !_online && _offlineScreens.isEmpty;

  /// Starts listening. Safe to call more than once.
  void start() {
    if (_started || _disposed) return;
    _started = true;
    if (_changes == null || _check == null) {
      final connectivity = Connectivity();
      _changes ??= connectivity.onConnectivityChanged;
      _check ??= connectivity.checkConnectivity;
    }
    WidgetsBinding.instance.addObserver(this);
    try {
      _subscription = _changes!.listen(
        (results) => _refresh(known: results, confirm: true),
        onError: (_) {},
      );
    } catch (_) {
      // No connectivity plugin on this platform: stay "online".
    }
    _refresh(confirm: true);
  }

  /// Looks again right now. Used by the "Retry" button.
  Future<bool> recheck() async {
    await _refresh(confirm: false);
    return _online;
  }

  /// [screen] keeps working without a connection; do not cover it.
  void allowOffline(Object screen) {
    if (_offlineScreens.add(screen)) _notifyLater();
  }

  /// [screen] has closed; the normal rule applies again.
  void requireOnline(Object screen) {
    if (_offlineScreens.remove(screen)) _notifyLater();
  }

  Future<void> _refresh({
    List<ConnectivityResult>? known,
    required bool confirm,
  }) async {
    final run = ++_run;
    var online = await _reachable(known);
    if (run != _run || _disposed) return;
    if (!online && _online && confirm && confirmAfter > Duration.zero) {
      await Future<void>.delayed(confirmAfter);
      if (run != _run || _disposed) return;
      online = await _reachable(null);
      if (run != _run || _disposed) return;
    }
    _setOnline(online);
  }

  Future<bool> _reachable(List<ConnectivityResult>? known) async {
    try {
      final results = known ?? await _check!();
      final none = results.isEmpty ||
          results.every((result) => result == ConnectivityResult.none);
      if (none) return false;
    } catch (_) {
      // The indicator is broken, not the network.
      return true;
    }
    try {
      return await _probe();
    } catch (_) {
      return true;
    }
  }

  void _setOnline(bool online) {
    if (online) {
      _retryTimer?.cancel();
      _retryTimer = null;
    } else {
      _retryTimer ??=
          Timer.periodic(retryEvery, (_) => _refresh(confirm: false));
    }
    if (online == _online) return;
    _online = online;
    notifyListeners();
  }

  // Screens register from initState/dispose, i.e. while the tree is being
  // built, when listeners may not be told to rebuild yet.
  void _notifyLater() {
    scheduleMicrotask(() {
      if (!_disposed) notifyListeners();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh(confirm: true);
  }

  /// The system back button must not close screens hidden under the page.
  @override
  Future<bool> didPopRoute() async => blocksApp;

  @override
  void dispose() {
    _disposed = true;
    if (_started) WidgetsBinding.instance.removeObserver(this);
    _subscription?.cancel();
    _retryTimer?.cancel();
    super.dispose();
  }
}

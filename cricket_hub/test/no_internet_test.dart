import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:cricket_hub/core/app_localization_delegates.dart';
import 'package:cricket_hub/l10n/generated/app_localizations.dart';
import 'package:cricket_hub/services/connectivity_service.dart';
import 'package:cricket_hub/widgets/no_internet_gate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

/// A network the test controls: which networks the phone reports, and
/// whether the internet behind them answers.
class _FakeNetwork {
  final _changes = StreamController<List<ConnectivityResult>>.broadcast();
  List<ConnectivityResult> _now = [ConnectivityResult.wifi];
  bool internet = true;
  bool pluginBroken = false;

  ConnectivityService service() => ConnectivityService(
        changes: _changes.stream,
        check: () async {
          if (pluginBroken) throw StateError('no connectivity plugin');
          return _now;
        },
        probe: () async => internet,
      );

  void report(List<ConnectivityResult> results) {
    _now = results;
    _changes.add(results);
  }

  void drop() => report([ConnectivityResult.none]);
  void restore() => report([ConnectivityResult.mobile]);
}

/// A screen with state, to prove the page does not throw the app away.
class _Counter extends StatefulWidget {
  const _Counter();

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int _taps = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => setState(() => _taps++),
            child: Text('taps $_taps'),
          ),
        ),
      );
}

Widget _app(
  ConnectivityService service, {
  Widget home = const _Counter(),
  Locale? locale,
}) =>
    ChangeNotifierProvider<ConnectivityService>.value(
      value: service,
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: appLocalizationDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => NoInternetGate(child: child!),
        home: home,
      ),
    );

const _title = 'No internet connection';

/// Long enough for the "is it really gone?" pause and the fade.
Future<void> _settleOffline(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 2));
  await tester.pump(const Duration(milliseconds: 300));
}

/// The "still offline" line is always laid out and faded in when needed.
double _stillOfflineOpacity(WidgetTester tester) => tester
    .widget<AnimatedOpacity>(find.ancestor(
      of: find.text('Still offline. Check your connection.'),
      matching: find.byType(AnimatedOpacity),
    ))
    .opacity;

void main() {
  late _FakeNetwork network;
  late ConnectivityService service;

  setUp(() {
    network = _FakeNetwork();
    service = network.service();
  });

  // Called inside each test so it runs before the framework checks for
  // timers left behind (the service polls while offline).
  void start() {
    service.start();
    addTearDown(service.dispose);
  }

  testWidgets('online: the app shows, not the page', (tester) async {
    start();
    await tester.pumpWidget(_app(service));
    await _settleOffline(tester);

    expect(service.isOnline, isTrue);
    expect(find.text('taps 0'), findsOneWidget);
    expect(find.text(_title), findsNothing);
  });

  testWidgets('no network: the page covers the app', (tester) async {
    start();
    await tester.pumpWidget(_app(service));
    network.drop();
    await _settleOffline(tester);

    expect(service.isOnline, isFalse);
    expect(find.text(_title), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    // The screen underneath cannot be tapped through the page.
    await tester.tap(find.text('taps 0', skipOffstage: false),
        warnIfMissed: false);
    await tester.pump();
    expect(find.text('taps 1'), findsNothing);
  });

  testWidgets('already offline when the app opens', (tester) async {
    network.drop();
    start();
    await tester.pumpWidget(_app(service));
    await _settleOffline(tester);

    expect(find.text(_title), findsOneWidget);
  });

  testWidgets('Wi-Fi with no internet behind it counts as offline',
      (tester) async {
    start();
    await tester.pumpWidget(_app(service));
    network.internet = false;
    network.report([ConnectivityResult.wifi]);
    await _settleOffline(tester);

    expect(find.text(_title), findsOneWidget);
  });

  testWidgets('a short drop while switching networks shows nothing',
      (tester) async {
    start();
    await tester.pumpWidget(_app(service));
    network.drop();
    await tester.pump(const Duration(milliseconds: 500));
    network.restore();
    await _settleOffline(tester);

    expect(service.isOnline, isTrue);
    expect(find.text(_title), findsNothing);
  });

  testWidgets('a broken connectivity plugin never blocks the app',
      (tester) async {
    network.pluginBroken = true;
    start();
    await tester.pumpWidget(_app(service));
    await _settleOffline(tester);

    expect(service.isOnline, isTrue);
    expect(find.text(_title), findsNothing);
  });

  testWidgets('the page clears by itself and the screen keeps its state',
      (tester) async {
    start();
    await tester.pumpWidget(_app(service));
    await tester.tap(find.text('taps 0'));
    await tester.pump();
    expect(find.text('taps 1'), findsOneWidget);

    network.drop();
    await _settleOffline(tester);
    expect(find.text(_title), findsOneWidget);

    // No event this time: the connection comes back quietly and the
    // service's own polling has to notice.
    network._now = [ConnectivityResult.mobile];
    await tester.pump(const Duration(seconds: 6));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(_title), findsNothing);
    expect(find.text('taps 1'), findsOneWidget);
    expect(find.text('Back online'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('Retry looks again and says so when still offline',
      (tester) async {
    start();
    await tester.pumpWidget(_app(service));
    network.drop();
    await _settleOffline(tester);

    expect(_stillOfflineOpacity(tester), 0);
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.text('Checking…'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.text('Retry'), findsOneWidget);
    expect(_stillOfflineOpacity(tester), 1);
    expect(find.text(_title), findsOneWidget);
  });

  testWidgets('Retry removes the page once the connection is back',
      (tester) async {
    start();
    await tester.pumpWidget(_app(service));
    network.drop();
    await _settleOffline(tester);

    network._now = [ConnectivityResult.wifi];
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(_title), findsNothing);
    expect(find.text('taps 0'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('a screen that works offline is not covered', (tester) async {
    start();
    await tester.pumpWidget(_app(service));
    final scoring = Object();
    service.allowOffline(scoring);
    network.drop();
    await _settleOffline(tester);

    expect(service.isOnline, isFalse);
    expect(find.text(_title), findsNothing);

    // Leaving that screen while still offline brings the page up.
    service.requireOnline(scoring);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(_title), findsOneWidget);
  });

  testWidgets('the back button does not close screens under the page',
      (tester) async {
    // Wired the way main.dart does it: created above MaterialApp, not lazy.
    await tester.pumpWidget(
      ChangeNotifierProvider<ConnectivityService>(
        lazy: false,
        create: (_) => service..start(),
        child: MaterialApp(
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => NoInternetGate(child: child!),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        const Scaffold(body: Text('second screen')),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('second screen'), findsOneWidget);

    network.drop();
    await _settleOffline(tester);
    expect(find.text(_title), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 500));

    network.restore();
    await _settleOffline(tester);
    expect(find.text(_title), findsNothing);
    expect(find.text('second screen'), findsOneWidget);

    // Online again, back works as usual.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle(const Duration(seconds: 3));
    expect(find.text('second screen'), findsNothing);
  });

  testWidgets('the page is translated', (tester) async {
    start();
    await tester.pumpWidget(_app(service, locale: const Locale('hi')));
    network.drop();
    await _settleOffline(tester);

    expect(find.text('इंटरनेट कनेक्शन नहीं है'), findsOneWidget);
    expect(find.text(_title), findsNothing);
  });

  testWidgets('the page fits a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    start();
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(320, 480),
          textScaler: TextScaler.linear(1.6),
        ),
        child: _app(service, locale: const Locale('ta')),
      ),
    );
    network.drop();
    await _settleOffline(tester);
    expect(tester.takeException(), isNull);

    // Everything is still reachable by scrolling.
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.pump();
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));

    expect(tester.takeException(), isNull);
  });
}

import 'package:cricket_hub/core/app_localization_delegates.dart';
import 'package:cricket_hub/core/app_theme.dart';
import 'package:cricket_hub/l10n/generated/app_localizations.dart';
import 'package:cricket_hub/providers/auth_provider.dart';
import 'package:cricket_hub/screens/auth/login_screen.dart';
import 'package:cricket_hub/screens/auth/profile_setup_screen.dart';
import 'package:cricket_hub/screens/home/main_shell.dart';
import 'package:cricket_hub/screens/splash_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

/// The splash stays up for three seconds when the app is opened, and only
/// then. These tests pin the cases that are easy to break:
///
///  * it must not leave early, even when sign-in is already known;
///  * it must still wait for a slow sign-in after the three seconds;
///  * Login returns to the splash route to be sent on, and that second
///    visit must not cost the user another three seconds;
///  * under a page the browser restored, it must not wait at all.

/// The real provider opens Firebase in its constructor, so the splash gets a
/// stand-in with just the four getters it reads.
class _FakeAuth extends ChangeNotifier implements AuthProvider {
  _FakeAuth({this.ready = true, this.loggedIn = false, this.setup = false});

  bool ready;
  bool loggedIn;
  bool setup;

  @override
  bool get isReady => ready;
  @override
  bool get isLoggedIn => loggedIn;
  @override
  bool get needsProfileSetup => setup;

  void becomeReady() {
    ready = true;
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _page(String name) => Scaffold(body: Center(child: Text(name)));

Widget _app(_FakeAuth auth, {String initialRoute = SplashScreen.route}) =>
    ChangeNotifierProvider<AuthProvider>.value(
      value: auth,
      child: MaterialApp(
        localizationsDelegates: appLocalizationDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light,
        initialRoute: initialRoute,
        routes: {
          SplashScreen.route: (_) => const SplashScreen(),
          LoginScreen.route: (_) => _page('login page'),
          ProfileSetupScreen.route: (_) => _page('profile setup page'),
          MainShell.route: (_) => _page('home page'),
          '/restored': (_) => _page('restored page'),
        },
      ),
    );

/// The spinner never settles, so the tests move the clock by hand.
Future<void> _wait(WidgetTester tester, Duration time) async {
  await tester.pump(time);
  await tester.pump(); // the frame that runs the redirect
  await tester.pump(const Duration(seconds: 1)); // page transition
  await tester.pump(); // the pages underneath are removed once it ends
}

void main() {
  setUp(SplashScreen.resetForTest);

  test('the splash is set to three seconds', () {
    expect(SplashScreen.minimumDuration, const Duration(seconds: 3));
  });

  testWidgets('stays for the full three seconds, then opens Login',
      (tester) async {
    await tester.pumpWidget(_app(_FakeAuth()));
    await tester.pump();

    await tester.pump(const Duration(milliseconds: 2900));
    // A page that has just been pushed is laid out off stage for one frame,
    // so it takes two frames to see an early redirect.
    await tester.pump();
    await tester.pump();
    expect(find.byType(SplashScreen), findsOneWidget,
        reason: 'left before three seconds were over');
    expect(find.text('login page'), findsNothing);

    await _wait(tester, const Duration(milliseconds: 100));
    expect(find.text('login page'), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing,
        reason: 'the splash must not stay under the next page');
  });

  testWidgets('a signed-in player with a profile lands on Home',
      (tester) async {
    await tester.pumpWidget(_app(_FakeAuth(loggedIn: true)));
    await _wait(tester, SplashScreen.minimumDuration);
    expect(find.text('home page'), findsOneWidget);
  });

  testWidgets('a signed-in player without a profile lands on profile setup',
      (tester) async {
    await tester.pumpWidget(_app(_FakeAuth(loggedIn: true, setup: true)));
    await _wait(tester, SplashScreen.minimumDuration);
    expect(find.text('profile setup page'), findsOneWidget);
  });

  testWidgets('waits for a sign-in that takes longer than three seconds',
      (tester) async {
    final auth = _FakeAuth(ready: false);
    await tester.pumpWidget(_app(auth));

    await _wait(tester, const Duration(seconds: 5));
    expect(find.byType(SplashScreen), findsOneWidget,
        reason: 'moved on before sign-in was known');

    auth.becomeReady();
    await _wait(tester, Duration.zero);
    expect(find.text('login page'), findsOneWidget);
  });

  testWidgets('does not wait again when Login sends the user back through it',
      (tester) async {
    final auth = _FakeAuth();
    await tester.pumpWidget(_app(auth));
    await _wait(tester, SplashScreen.minimumDuration);
    expect(find.text('login page'), findsOneWidget);

    // What LoginScreen does after a successful sign-in.
    auth.loggedIn = true;
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamedAndRemoveUntil(SplashScreen.route, (_) => false);
    await _wait(tester, Duration.zero);

    expect(find.text('home page'), findsOneWidget,
        reason: 'the second visit made the user wait');
  });

  testWidgets('does not wait under a page the browser restored',
      (tester) async {
    // Flutter builds "/" and then "/restored" on top of it for this URL.
    await tester.pumpWidget(_app(_FakeAuth(), initialRoute: '/restored'));
    await _wait(tester, Duration.zero);

    expect(find.text('login page'), findsOneWidget);
    expect(find.text('restored page'), findsNothing);
  });

  testWidgets('leaving the splash early does not leave a timer behind',
      (tester) async {
    await tester.pumpWidget(_app(_FakeAuth(ready: false)));
    await tester.pump(const Duration(seconds: 1));

    // Replacing the app disposes the splash while its timer is still running.
    // A timer left pending fails the test by itself.
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

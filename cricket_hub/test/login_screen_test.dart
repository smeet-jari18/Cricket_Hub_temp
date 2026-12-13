import 'dart:async';

import 'package:cricket_hub/core/app_localization_delegates.dart';
import 'package:cricket_hub/core/app_theme.dart';
import 'package:cricket_hub/core/auth_error_text.dart';
import 'package:cricket_hub/l10n/generated/app_localizations.dart';
import 'package:cricket_hub/models/app_user.dart';
import 'package:cricket_hub/providers/auth_provider.dart';
import 'package:cricket_hub/screens/auth/login_screen.dart';
import 'package:cricket_hub/screens/splash_screen.dart';
import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

/// Sign-in is by email and password (and Google). These tests drive the real
/// login screen with a stand-in for the provider and pin:
///
///  * what is checked on the phone before anything is sent;
///  * exactly what is handed to Firebase (email trimmed, password untouched);
///  * what the user is told when Firebase says no;
///  * the "Forgot password?" path;
///  * that every reason has wording in English, Hindi and Tamil.

/// The real provider opens Firebase in its constructor, so the screen gets a
/// stand-in that records what it was asked to do.
class _FakeAuth extends ChangeNotifier implements AuthProvider {
  final calls = <String>[];

  /// What the next request ends with. Null means it succeeds.
  AuthError? failWith;

  /// When set, a request waits for this before it answers.
  Completer<void>? gate;

  bool _loading = false;
  AuthError? _error;

  @override
  AppUser? get appUser => null;
  @override
  User? get firebaseUser => null;
  @override
  bool get isLoading => _loading;
  @override
  String? get errorMessage => _error == null ? null : 'error';
  @override
  AuthError? get errorCode => _error;
  @override
  bool get isLoggedIn => false;
  @override
  bool get isReady => true;
  @override
  bool get needsProfileSetup => false;

  Future<bool> _request(String call) async {
    calls.add(call);
    _loading = true;
    _error = null;
    notifyListeners();
    if (gate != null) await gate!.future;
    _loading = false;
    _error = failWith;
    notifyListeners();
    return failWith == null;
  }

  @override
  Future<bool> signInWithEmail(String email, String password) =>
      _request('signIn|$email|$password');
  @override
  Future<bool> signUpWithEmail(String email, String password) =>
      _request('signUp|$email|$password');
  @override
  Future<bool> sendPasswordReset(String email) => _request('reset|$email');
  @override
  Future<bool> signInWithGoogle() => _request('google');
  @override
  Future<void> completeProfile({
    required String name,
    required String battingStyle,
    required String bowlingStyle,
  }) async {}
  @override
  Future<void> signOut() async {}
  @override
  void clearError() {
    _error = null;
    notifyListeners();
  }
}

Widget _app(_FakeAuth auth, {Locale locale = const Locale('en')}) =>
    ChangeNotifierProvider<AuthProvider>.value(
      value: auth,
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: appLocalizationDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light,
        initialRoute: LoginScreen.route,
        routes: {
          LoginScreen.route: (_) => const LoginScreen(),
          SplashScreen.route: (_) =>
              const Scaffold(body: Center(child: Text('signed in page'))),
        },
      ),
    );

final _email = find.byKey(const Key('login-email'));
final _password = find.byKey(const Key('login-password'));
final _confirm = find.byKey(const Key('login-confirm'));
final _submit = find.byKey(const Key('login-submit'));
final _switchMode = find.byKey(const Key('login-switch-mode'));
final _forgot = find.byKey(const Key('login-forgot'));

/// The form is taller than the test window, so a button is scrolled to
/// before it is tapped.
Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<AppLocalizations> _l10n(String code) =>
    AppLocalizations.delegate.load(Locale(code));

void main() {
  group('sign in', () {
    testWidgets('asks for an email and a password, not a phone number',
        (tester) async {
      await tester.pumpWidget(_app(_FakeAuth()));
      await tester.pumpAndSettle();

      expect(_email, findsOneWidget);
      expect(_password, findsOneWidget);
      expect(_confirm, findsNothing);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Forgot password?'), findsOneWidget);
      expect(find.text('Continue with Google'), findsOneWidget);
      expect(find.textContaining('Mobile'), findsNothing);
      expect(find.textContaining('+91'), findsNothing);

      final email = tester.widget<TextField>(_email);
      expect(email.keyboardType, TextInputType.emailAddress);
      expect(email.autofillHints, contains(AutofillHints.email));
      final password = tester.widget<TextField>(_password);
      expect(password.obscureText, isTrue);
      expect(password.autofillHints, contains(AutofillHints.password));
    });

    testWidgets('sends nothing while the form is empty', (tester) async {
      final auth = _FakeAuth();
      await tester.pumpWidget(_app(auth));
      await tester.pumpAndSettle();

      await _tap(tester, _submit);

      expect(auth.calls, isEmpty);
      expect(find.text('Enter a valid email address.'), findsOneWidget);
      expect(find.text('Enter your password.'), findsOneWidget);
    });

    for (final bad in ['player', 'player@', '@example.com', 'player@example',
        'pla yer@example.com', 'player@@example.com']) {
      testWidgets('rejects "$bad" as an email', (tester) async {
        final auth = _FakeAuth();
        await tester.pumpWidget(_app(auth));
        await tester.pumpAndSettle();

        await tester.enterText(_email, bad);
        await tester.enterText(_password, 'secret-password');
        await _tap(tester, _submit);

        expect(auth.calls, isEmpty);
        expect(find.text('Enter a valid email address.'), findsOneWidget);
      });
    }

    testWidgets('trims the email, leaves the password alone, then moves on',
        (tester) async {
      final auth = _FakeAuth();
      await tester.pumpWidget(_app(auth));
      await tester.pumpAndSettle();

      await tester.enterText(_email, '  Player.One@Example.com ');
      await tester.enterText(_password, ' pass word ');
      await _tap(tester, _submit);

      expect(auth.calls, ['signIn|Player.One@Example.com| pass word ']);
      expect(find.text('signed in page'), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
    });

    testWidgets('accepts a short password: an older account may have one',
        (tester) async {
      final auth = _FakeAuth();
      await tester.pumpWidget(_app(auth));
      await tester.pumpAndSettle();

      await tester.enterText(_email, 'player@example.com');
      await tester.enterText(_password, 'abc123');
      await _tap(tester, _submit);

      expect(auth.calls, ['signIn|player@example.com|abc123']);
    });

    testWidgets('the keyboard\'s done key signs in', (tester) async {
      final auth = _FakeAuth();
      await tester.pumpWidget(_app(auth));
      await tester.pumpAndSettle();

      await tester.enterText(_email, 'player@example.com');
      await tester.enterText(_password, 'secret-password');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(auth.calls, ['signIn|player@example.com|secret-password']);
    });

    testWidgets('a wrong password keeps the user here and says why',
        (tester) async {
      final auth = _FakeAuth()..failWith = AuthError.wrongCredentials;
      await tester.pumpWidget(_app(auth));
      await tester.pumpAndSettle();

      await tester.enterText(_email, 'player@example.com');
      await tester.enterText(_password, 'not-the-password');
      await _tap(tester, _submit);

      expect(find.text('signed in page'), findsNothing);
      expect(find.text('The email or password is not correct.'),
          findsOneWidget);
      // Both fields keep what was typed, so only the mistake is retyped.
      expect(tester.widget<TextField>(_email).controller!.text,
          'player@example.com');
      expect(tester.widget<TextField>(_password).controller!.text,
          'not-the-password');
    });

    testWidgets('shows progress and blocks a second tap while it waits',
        (tester) async {
      final auth = _FakeAuth()..gate = Completer<void>();
      await tester.pumpWidget(_app(auth));
      await tester.pumpAndSettle();

      await tester.enterText(_email, 'player@example.com');
      await tester.enterText(_password, 'secret-password');
      await tester.ensureVisible(_submit);
      await tester.tap(_submit);
      await tester.pump();

      expect(find.text('Signing in…'), findsOneWidget);
      expect(tester.widget<ElevatedButton>(_submit).onPressed, isNull);
      expect(tester.widget<TextButton>(_forgot).onPressed, isNull);
      expect(tester.widget<TextButton>(_switchMode).onPressed, isNull);

      auth.gate!.complete();
      await tester.pumpAndSettle();
      expect(auth.calls, hasLength(1));
      expect(find.text('signed in page'), findsOneWidget);
    });

    testWidgets('the eye button shows and hides the password', (tester) async {
      await tester.pumpWidget(_app(_FakeAuth()));
      await tester.pumpAndSettle();
      final eye = find.byKey(const Key('login-show-password'));

      expect(tester.widget<TextField>(_password).obscureText, isTrue);
      await _tap(tester, eye);
      expect(tester.widget<TextField>(_password).obscureText, isFalse);
      await _tap(tester, eye);
      expect(tester.widget<TextField>(_password).obscureText, isTrue);
    });
  });

  group('create account', () {
    Future<_FakeAuth> open(WidgetTester tester) async {
      final auth = _FakeAuth();
      await tester.pumpWidget(_app(auth));
      await tester.pumpAndSettle();
      await _tap(tester, _switchMode);
      return auth;
    }

    testWidgets('adds a second password box and drops "Forgot password?"',
        (tester) async {
      await open(tester);

      expect(find.text('Create your account'), findsOneWidget);
      expect(_confirm, findsOneWidget);
      expect(_forgot, findsNothing);
      expect(find.text('At least 8 characters.'), findsOneWidget);
      expect(tester.widget<TextField>(_password).autofillHints,
          contains(AutofillHints.newPassword));
    });

    testWidgets('rejects a password shorter than eight characters',
        (tester) async {
      final auth = await open(tester);

      await tester.enterText(_email, 'new@example.com');
      await tester.enterText(_password, '1234567');
      await tester.enterText(_confirm, '1234567');
      await _tap(tester, _submit);

      expect(auth.calls, isEmpty);
      expect(find.text('Use at least 8 characters.'), findsOneWidget);
    });

    testWidgets('rejects two passwords that differ', (tester) async {
      final auth = await open(tester);

      await tester.enterText(_email, 'new@example.com');
      await tester.enterText(_password, 'secret-password');
      await tester.enterText(_confirm, 'secret-passw0rd');
      await _tap(tester, _submit);

      expect(auth.calls, isEmpty);
      expect(find.text('The two passwords do not match.'), findsOneWidget);
    });

    testWidgets('creates the account and moves on', (tester) async {
      final auth = await open(tester);

      await tester.enterText(_email, ' new@example.com');
      await tester.enterText(_password, 'secret-password');
      await tester.enterText(_confirm, 'secret-password');
      await _tap(tester, _submit);

      expect(auth.calls, ['signUp|new@example.com|secret-password']);
      expect(find.text('signed in page'), findsOneWidget);
    });

    testWidgets('an email that is taken says so', (tester) async {
      final auth = await open(tester);
      auth.failWith = AuthError.emailInUse;

      await tester.enterText(_email, 'taken@example.com');
      await tester.enterText(_password, 'secret-password');
      await tester.enterText(_confirm, 'secret-password');
      await _tap(tester, _submit);

      expect(find.text('signed in page'), findsNothing);
      expect(
          find.text(
              'An account with this email already exists. Sign in instead.'),
          findsOneWidget);
    });

    testWidgets('going back to sign in keeps the email and clears the errors',
        (tester) async {
      final auth = await open(tester);
      auth.failWith = AuthError.emailInUse;

      await tester.enterText(_email, 'taken@example.com');
      await tester.enterText(_password, 'secret-password');
      await tester.enterText(_confirm, 'secret-password');
      await _tap(tester, _submit);
      await _tap(tester, _switchMode);

      expect(find.text('Sign in to play'), findsOneWidget);
      expect(_confirm, findsNothing);
      expect(find.textContaining('already exists'), findsNothing);
      expect(tester.widget<TextField>(_email).controller!.text,
          'taken@example.com');
    });
  });

  group('forgot password', () {
    testWidgets('needs the email first', (tester) async {
      final auth = _FakeAuth();
      await tester.pumpWidget(_app(auth));
      await tester.pumpAndSettle();

      await _tap(tester, _forgot);

      expect(auth.calls, isEmpty);
      expect(find.text('Enter a valid email address.'), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('sends the link and says where to look', (tester) async {
      final auth = _FakeAuth();
      await tester.pumpWidget(_app(auth));
      await tester.pumpAndSettle();

      await tester.enterText(_email, ' player@example.com ');
      await _tap(tester, _forgot);

      expect(auth.calls, ['reset|player@example.com']);
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Check your email'), findsOneWidget);
      expect(find.textContaining('player@example.com'), findsWidgets);

      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('says so when the email could not be sent', (tester) async {
      final auth = _FakeAuth()..failWith = AuthError.network;
      await tester.pumpWidget(_app(auth));
      await tester.pumpAndSettle();

      await tester.enterText(_email, 'player@example.com');
      await _tap(tester, _forgot);

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.textContaining('No internet connection'), findsOneWidget);
    });
  });

  group('wording', () {
    test('Firebase error codes map to the right reason', () {
      const fallback = AuthError.emailSignIn;
      AuthError of(String code) => authErrorForCode(code, fallback: fallback);

      // What Firebase answers today for a wrong password or unknown email,
      // and the two older codes for the same thing.
      expect(of('invalid-credential'), AuthError.wrongCredentials);
      expect(of('wrong-password'), AuthError.wrongCredentials);
      expect(of('user-not-found'), AuthError.wrongCredentials);
      expect(of('invalid-email'), AuthError.invalidEmail);
      expect(of('email-already-in-use'), AuthError.emailInUse);
      expect(of('weak-password'), AuthError.weakPassword);
      expect(of('user-disabled'), AuthError.accountDisabled);
      expect(of('operation-not-allowed'), AuthError.emailSignInDisabled);
      expect(of('too-many-requests'), AuthError.tooManyAttempts);
      expect(of('network-request-failed'), AuthError.network);
      expect(of('something-new'), fallback);
      expect(authErrorForCode('something-new',
          fallback: AuthError.emailSignUp), AuthError.emailSignUp);
    });

    for (final code in ['en', 'hi', 'ta']) {
      test('every reason has its own sentence in $code', () async {
        final l10n = await _l10n(code);
        final seen = <String>{};
        for (final error in AuthError.values) {
          final auth = _FakeAuth()..failWith = error;
          await auth.signInWithEmail('a@b.co', 'x');
          final text = authErrorText(l10n, auth);
          expect(text, isNotNull, reason: '$error in $code');
          expect(text!.trim(), isNotEmpty, reason: '$error in $code');
          expect(seen.add(text), isTrue,
              reason: '$error in $code repeats another reason: "$text"');
        }
      });
    }

    for (final code in ['hi', 'ta']) {
      testWidgets('both forms fit a small phone in $code', (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final auth = _FakeAuth()..failWith = AuthError.wrongCredentials;
        await tester.pumpWidget(_app(auth, locale: Locale(code)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // With the field errors and the error box showing.
        await _tap(tester, _submit);
        await tester.enterText(_email, 'player@example.com');
        await tester.enterText(_password, 'not-the-password');
        await _tap(tester, _submit);
        expect(tester.takeException(), isNull);

        await _tap(tester, _switchMode);
        await _tap(tester, _submit);
        expect(tester.takeException(), isNull);
      });
    }
  });
}

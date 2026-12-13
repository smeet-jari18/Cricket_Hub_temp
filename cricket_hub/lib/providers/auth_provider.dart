import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';

/// What went wrong, as a code the UI translates (the provider has no
/// BuildContext, so it must not hold user-facing sentences).
enum AuthError {
  profileLoad,
  sessionRestore,
  emailSignIn,
  emailSignUp,
  passwordReset,
  wrongCredentials,
  invalidEmail,
  emailInUse,
  weakPassword,
  accountDisabled,
  emailSignInDisabled,
  tooManyAttempts,
  network,
  googleSignIn,
  profileSave,
}

/// Turns a Firebase Auth error code into a reason the UI can translate.
/// [fallback] is used for codes the app has no specific wording for.
AuthError authErrorForCode(String code, {required AuthError fallback}) {
  switch (code) {
    // Newer Firebase projects answer `invalid-credential` for both a wrong
    // password and an unknown email, so nobody can test which emails exist.
    case 'invalid-credential':
    case 'wrong-password':
    case 'user-not-found':
    case 'INVALID_LOGIN_CREDENTIALS':
      return AuthError.wrongCredentials;
    case 'invalid-email':
    case 'missing-email':
      return AuthError.invalidEmail;
    case 'email-already-in-use':
      return AuthError.emailInUse;
    case 'weak-password':
    case 'password-does-not-meet-requirements':
      return AuthError.weakPassword;
    case 'user-disabled':
      return AuthError.accountDisabled;
    case 'operation-not-allowed':
      return AuthError.emailSignInDisabled;
    case 'too-many-requests':
      return AuthError.tooManyAttempts;
    case 'network-request-failed':
      return AuthError.network;
    default:
      return fallback;
  }
}

/// Central auth state for the whole app (Provider).
/// Screens call: `context.watch<AuthProvider>()`
class AuthProvider extends ChangeNotifier {
  final AuthService _service = AuthService();

  User? _firebaseUser;
  AppUser? _appUser;
  bool _loading = false;
  bool _authInitialized = false;
  bool _profileLoaded = false;
  String? _errorMessage;
  AuthError? _errorCode;

  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<AppUser?>? _profileSubscription;

  User? get firebaseUser => _firebaseUser;
  AppUser? get appUser => _appUser;
  bool get isLoading => _loading;
  String? get errorMessage => _errorMessage;

  /// Set for the app's own failures. Null when [errorMessage] is a message
  /// that came straight from Firebase.
  AuthError? get errorCode => _errorCode;
  bool get isLoggedIn => _firebaseUser != null;

  /// Splash waits for Firebase Auth and, when signed in, the profile document.
  bool get isReady =>
      _authInitialized && (_firebaseUser == null || _profileLoaded);

  bool get needsProfileSetup => _firebaseUser != null &&
      _profileLoaded &&
      (_appUser == null || !_appUser!.isProfileComplete);

  AuthProvider() {
    _authSubscription = _service.authStateChanges.listen(
      (user) {
        _firebaseUser = user;
        _appUser = null;
        _authInitialized = true;
        _profileLoaded = user == null;
        _profileSubscription?.cancel();

        if (user != null) {
          _profileSubscription = _service.userDocStream(user.uid).listen(
            (profile) {
              _appUser = profile;
              _profileLoaded = true;
              notifyListeners();
            },
            onError: (Object error) {
              _profileLoaded = true;
              _errorMessage = 'Could not load your profile. Please try again.';
              _errorCode = AuthError.profileLoad;
              notifyListeners();
            },
          );
        }
        notifyListeners();
      },
      onError: (Object error) {
        _firebaseUser = null;
        _appUser = null;
        _authInitialized = true;
        _profileLoaded = true;
        _errorMessage = 'Could not restore your sign-in session.';
        _errorCode = AuthError.sessionRestore;
        notifyListeners();
      },
    );
  }

  // ---- wrapped service calls (loading + error state for UI) ----

  Future<bool> signInWithEmail(String email, String password) async {
    _setLoading(true);
    try {
      await _service.signInWithEmail(email: email, password: password);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      debugPrint('signInWithEmail failed [${e.code}]');
      _setError('Could not sign in. Please try again.',
          authErrorForCode(e.code, fallback: AuthError.emailSignIn));
      return false;
    } catch (e) {
      _setError('Could not sign in. Please try again.', AuthError.emailSignIn);
      return false;
    }
  }

  Future<bool> signUpWithEmail(String email, String password) async {
    _setLoading(true);
    try {
      await _service.signUpWithEmail(email: email, password: password);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      debugPrint('signUpWithEmail failed [${e.code}]');
      _setError('Could not create the account. Please try again.',
          authErrorForCode(e.code, fallback: AuthError.emailSignUp));
      return false;
    } catch (e) {
      _setError('Could not create the account. Please try again.',
          AuthError.emailSignUp);
      return false;
    }
  }

  /// Returns true when Firebase accepted the request. That does not say an
  /// account exists for [email]: Firebase keeps that private on purpose.
  Future<bool> sendPasswordReset(String email) async {
    _setLoading(true);
    try {
      await _service.sendPasswordReset(email);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      debugPrint('sendPasswordReset failed [${e.code}]');
      // An unknown address is not an error the user should be told about.
      if (e.code == 'user-not-found') {
        _setLoading(false);
        return true;
      }
      _setError('Could not send the reset email. Please try again.',
          authErrorForCode(e.code, fallback: AuthError.passwordReset));
      return false;
    } catch (e) {
      _setError('Could not send the reset email. Please try again.',
          AuthError.passwordReset);
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    _setLoading(true);
    try {
      await _service.signInWithGoogle();
      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Google sign-in failed. Check your connection and try again.',
          AuthError.googleSignIn);
      return false;
    }
  }

  Future<void> completeProfile({
    required String name,
    required String battingStyle,
    required String bowlingStyle,
  }) async {
    _setLoading(true);
    try {
      await _service.completeProfile(
        name: name,
        battingStyle: battingStyle,
        bowlingStyle: bowlingStyle,
      );
      _setLoading(false);
    } catch (e) {
      _setError('Could not save your profile. Please try again.',
          AuthError.profileSave);
      rethrow;
    }
  }

  Future<void> signOut() => _service.signOut();

  void _setLoading(bool value) {
    _loading = value;
    if (value) {
      _errorMessage = null;
      _errorCode = null;
    }
    notifyListeners();
  }

  void _setError(String message, [AuthError? code]) {
    _loading = false;
    _errorMessage = message;
    _errorCode = code;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    _errorCode = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _profileSubscription?.cancel();
    super.dispose();
  }
}

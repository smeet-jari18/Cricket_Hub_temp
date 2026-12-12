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
  otpSend,
  otpInvalidPhone,
  otpTooMany,
  network,
  otpWrong,
  googleSignIn,
  profileSave,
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
  /// that came straight from Firebase (e.g. "invalid phone number").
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

  Future<void> sendOtp(String phoneNumber,
      {required void Function(String verificationId) onCodeSent}) async {
    _setLoading(true);
    try {
      await _service.sendOtp(
        phoneNumber: phoneNumber,
        onCodeSent: (verificationId) {
          _setLoading(false);
          onCodeSent(verificationId);
        },
        onError: (message, code) {
          // Firebase's own text is English and often technical ("Error",
          // "internal-error"), so the screen gets a reason it can translate.
          debugPrint('sendOtp failed [$code]: $message');
          _setError(message, _otpSendError(code));
        },
      );
    } catch (e) {
      _setError('Could not send OTP. Please try again.', AuthError.otpSend);
    }
  }

  Future<bool> verifyOtp(String verificationId, String smsCode) async {
    _setLoading(true);
    try {
      await _service.verifyOtp(verificationId: verificationId, smsCode: smsCode);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Wrong OTP or expired. Please try again.', AuthError.otpWrong);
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

  static AuthError _otpSendError(String code) {
    switch (code) {
      case 'invalid-phone-number':
      case 'missing-phone-number':
        return AuthError.otpInvalidPhone;
      case 'too-many-requests':
      case 'quota-exceeded':
        return AuthError.otpTooMany;
      case 'network-request-failed':
        return AuthError.network;
      default:
        return AuthError.otpSend;
    }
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

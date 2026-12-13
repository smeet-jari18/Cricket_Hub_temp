import '../l10n/generated/app_localizations.dart';
import '../providers/auth_provider.dart';

/// The auth error to show, in the reader's language. Returns null when there
/// is nothing to show.
String? authErrorText(AppLocalizations l10n, AuthProvider auth) {
  switch (auth.errorCode) {
    case AuthError.profileLoad:
      return l10n.authErrProfileLoad;
    case AuthError.sessionRestore:
      return l10n.authErrSession;
    case AuthError.emailSignIn:
      return l10n.authErrEmailSignIn;
    case AuthError.emailSignUp:
      return l10n.authErrSignUp;
    case AuthError.passwordReset:
      return l10n.authErrPasswordReset;
    case AuthError.wrongCredentials:
      return l10n.authErrWrongCredentials;
    case AuthError.invalidEmail:
      return l10n.authErrInvalidEmail;
    case AuthError.emailInUse:
      return l10n.authErrEmailInUse;
    case AuthError.weakPassword:
      return l10n.authErrWeakPassword;
    case AuthError.accountDisabled:
      return l10n.authErrAccountDisabled;
    case AuthError.emailSignInDisabled:
      return l10n.authErrEmailDisabled;
    case AuthError.tooManyAttempts:
      return l10n.authErrTooMany;
    case AuthError.network:
      return l10n.authErrNetwork;
    case AuthError.googleSignIn:
      return l10n.authErrGoogle;
    case AuthError.profileSave:
      return l10n.authErrProfileSave;
    case null:
      // A message from Firebase itself; shown as-is.
      return auth.errorMessage;
  }
}

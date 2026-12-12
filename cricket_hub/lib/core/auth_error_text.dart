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
    case AuthError.otpSend:
      return l10n.authErrOtpSend;
    case AuthError.otpInvalidPhone:
      return l10n.authErrInvalidPhone;
    case AuthError.otpTooMany:
      return l10n.authErrTooMany;
    case AuthError.network:
      return l10n.authErrNetwork;
    case AuthError.otpWrong:
      return l10n.authErrOtpWrong;
    case AuthError.googleSignIn:
      return l10n.authErrGoogle;
    case AuthError.profileSave:
      return l10n.authErrProfileSave;
    case null:
      // A message from Firebase itself; shown as-is.
      return auth.errorMessage;
  }
}

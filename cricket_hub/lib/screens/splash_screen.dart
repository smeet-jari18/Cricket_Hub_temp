import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../providers/auth_provider.dart';
import 'auth/login_screen.dart';
import 'auth/profile_setup_screen.dart';
import 'home/main_shell.dart';
import '../l10n/generated/app_localizations.dart';

/// Flow 1 of the App Flow doc:
/// Splash -> (logged in? Home : Login) -> (new user? Profile Setup : Home)
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static const String route = '/';

  /// How long the logo stays up when the app is opened. Sign-in can take
  /// longer than this, and then the splash waits for it as before.
  static const Duration minimumDuration = Duration(seconds: 3);

  // Only the first splash of an app run waits. Login comes back to
  // this route to be sent on, and must not show the logo for 3 seconds again.
  static bool _shownOnce = false;

  @visibleForTesting
  static void resetForTest() => _shownOnce = false;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _hold;
  bool _started = false;
  bool _holdOver = true;
  bool _leaving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    final firstOfThisRun = !SplashScreen._shownOnce;
    SplashScreen._shownOnce = true;
    // After a browser refresh the splash sits under the page the browser
    // restored. Nobody can see it there, so it sends the user on at once.
    final visible = ModalRoute.of(context)?.isCurrent ?? true;
    if (firstOfThisRun && visible) {
      _holdOver = false;
      _hold = Timer(SplashScreen.minimumDuration, () {
        if (mounted) setState(() => _holdOver = true);
      });
    }
  }

  @override
  void dispose() {
    _hold?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = context.watch<AuthProvider>();

    if (auth.isReady && _holdOver && !_leaving) {
      _leaving = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;

        final destination = !auth.isLoggedIn
            ? LoginScreen.route
            : auth.needsProfileSetup
                ? ProfileSetupScreen.route
                : MainShell.route;
        // Clear the whole stack: nothing (not the splash, and not a page the
        // browser restored after a refresh) may stay underneath, or "back to
        // home" later lands on the wrong screen.
        Navigator.pushNamedAndRemoveUntil(context, destination, (_) => false);
      });
    }

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // The real mark, not a Material stand-in. `assets/images/logo.png`
            // is generated from `assets/branding/logo_source.png` by
            // `tools/make_icons.py`, so the splash and the launcher icon can
            // never drift apart.
            Image.asset('assets/images/logo.png', width: 128, height: 128),
            const SizedBox(height: 18),
            const Text('CricketHub',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                )),
            const SizedBox(height: 8),
            Text(l10n.splashTagline,
                style: const TextStyle(color: AppTheme.textSecondary)),
            const SizedBox(height: 32),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

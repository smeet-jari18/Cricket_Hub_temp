import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../l10n/generated/app_localizations.dart';
import '../screens/splash_screen.dart';

/// Shown when a page that needs data from the previous screen is opened on
/// its own (browser refresh, pasted link). Offers the way back into the app.
class RouteFallbackScreen extends StatelessWidget {
  const RouteFallbackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.refresh_rounded,
                    size: 44, color: AppTheme.textSecondary),
                const SizedBox(height: 14),
                Text(
                  l10n.routeFallbackTitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.routeFallbackBody,
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: () => Navigator.pushNamedAndRemoveUntil(
                      context, SplashScreen.route, (_) => false),
                  child: Text(l10n.backToHome),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

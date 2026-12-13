import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../l10n/generated/app_localizations.dart';
import '../services/connectivity_service.dart';

/// Covers the whole app with [NoInternetScreen] while there is no connection.
///
/// It sits in `MaterialApp.builder`, above the navigator, so every screen is
/// covered without each one having to check. The screens underneath stay
/// alive: when the connection returns the user is exactly where they were,
/// with whatever they had typed.
class NoInternetGate extends StatefulWidget {
  const NoInternetGate({super.key, required this.child});

  final Widget child;

  @override
  State<NoInternetGate> createState() => _NoInternetGateState();
}

class _NoInternetGateState extends State<NoInternetGate> {
  ConnectivityService? _service;
  bool _blocked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final service = context.read<ConnectivityService?>();
    if (identical(service, _service)) return;
    _service?.removeListener(_onChanged);
    _service = service?..addListener(_onChanged);
    _blocked = service?.blocksApp ?? false;
  }

  void _onChanged() {
    final service = _service;
    if (service == null || !mounted) return;
    final blocked = service.blocksApp;
    if (blocked == _blocked) return;
    final cameBack = _blocked && service.isOnline;
    setState(() => _blocked = blocked);
    if (blocked) {
      // Otherwise the keyboard stays open on top of the page.
      FocusManager.instance.primaryFocus?.unfocus();
    } else if (cameBack) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(l10n.backOnline),
          duration: const Duration(seconds: 2),
        ));
    }
  }

  @override
  void dispose() {
    _service?.removeListener(_onChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ExcludeFocus(
          excluding: _blocked,
          child: ExcludeSemantics(excluding: _blocked, child: widget.child),
        ),
        Positioned.fill(
          child: IgnorePointer(
            ignoring: !_blocked,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: _blocked
                  ? NoInternetScreen(onRetry: _service!.recheck)
                  : const SizedBox.shrink(),
            ),
          ),
        ),
      ],
    );
  }
}

/// The page itself: what is wrong, what to do, and a button to look again.
class NoInternetScreen extends StatefulWidget {
  const NoInternetScreen({super.key, required this.onRetry});

  /// Looks for the connection again; completes with true when it is back.
  final Future<bool> Function() onRetry;

  @override
  State<NoInternetScreen> createState() => _NoInternetScreenState();
}

class _NoInternetScreenState extends State<NoInternetScreen> {
  bool _checking = false;
  bool _stillOffline = false;

  Future<void> _retry() async {
    setState(() {
      _checking = true;
      _stillOffline = false;
    });
    // A check that fails instantly would look as if the button did nothing.
    final results = await Future.wait<Object?>([
      widget.onRetry(),
      Future<void>.delayed(const Duration(milliseconds: 600)),
    ]);
    if (!mounted) return;
    setState(() {
      _checking = false;
      _stillOffline = results.first != true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Material(
      color: AppTheme.background,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: const BoxDecoration(
                      color: AppTheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.wifi_off_rounded,
                        size: 46, color: AppTheme.primary),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    l10n.noInternetTitle,
                    textAlign: TextAlign.center,
                    style: text.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.noInternetBody,
                    textAlign: TextAlign.center,
                    style: text.bodyMedium
                        ?.copyWith(color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _checking ? null : _retry,
                    icon: _checking
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.refresh_rounded),
                    label: Text(_checking ? l10n.noInternetChecking : l10n.retry),
                  ),
                  const SizedBox(height: 12),
                  // Always laid out, so the page does not jump when it shows.
                  AnimatedOpacity(
                    opacity: _stillOffline ? 1 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Text(
                      l10n.noInternetStillOffline,
                      textAlign: TextAlign.center,
                      style: text.bodySmall
                          ?.copyWith(color: AppTheme.accentText),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

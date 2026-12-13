import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/player_hero_banner.dart';
import '../../core/auth_error_text.dart';
import '../splash_screen.dart';
import '../../l10n/generated/app_localizations.dart';

/// Email and password sign-in, account creation and Google sign-in.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.createAccount = false});

  static const String route = '/login';

  /// Shortest password accepted for a new account. Signing in only asks for
  /// a password that is not empty, so an older, shorter one still works.
  static const int minPasswordLength = 8;

  /// Opens on "Create account" instead of "Sign in".
  final bool createAccount;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

enum _Action { submit, reset, google }

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();

  /// Something before the @, something after it, and a dot in the domain.
  /// Firebase does the real check; this only catches slips of the finger.
  static final RegExp _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  late bool _creating = widget.createAccount;
  bool _showPassword = false;
  String? _emailError;
  String? _passwordError;
  String? _confirmError;

  /// Which button started the request in flight, so only that one spins.
  _Action? _running;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  void _switchMode() {
    context.read<AuthProvider>().clearError();
    setState(() {
      _creating = !_creating;
      _confirmController.clear();
      _emailError = null;
      _passwordError = null;
      _confirmError = null;
    });
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final auth = context.read<AuthProvider>();
    if (auth.isLoading) return;
    auth.clearError();

    final email = _emailController.text.trim();
    final password = _passwordController.text;
    setState(() {
      _emailError = _emailPattern.hasMatch(email) ? null : l10n.loginErrEmail;
      if (password.isEmpty) {
        _passwordError = l10n.loginErrPasswordEmpty;
      } else if (_creating && password.length < LoginScreen.minPasswordLength) {
        _passwordError = l10n.loginErrPasswordShort;
      } else {
        _passwordError = null;
      }
      _confirmError = _creating &&
              _passwordError == null &&
              _confirmController.text != password
          ? l10n.loginErrPasswordMismatch
          : null;
    });
    if (_emailError != null || _passwordError != null || _confirmError != null) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _running = _Action.submit);
    final ok = _creating
        ? await auth.signUpWithEmail(email, password)
        : await auth.signInWithEmail(email, password);
    if (!mounted) return;
    setState(() => _running = null);
    if (!ok) return;

    // Lets the phone offer to save the email and password.
    TextInput.finishAutofillContext();
    // The splash decides between profile setup and home once the profile
    // has loaded.
    Navigator.pushNamedAndRemoveUntil(
        context, SplashScreen.route, (_) => false);
  }

  Future<void> _resetPassword() async {
    final l10n = AppLocalizations.of(context);
    final auth = context.read<AuthProvider>();
    if (auth.isLoading) return;
    auth.clearError();

    final email = _emailController.text.trim();
    if (!_emailPattern.hasMatch(email)) {
      setState(() => _emailError = l10n.loginErrEmail);
      return;
    }

    setState(() => _running = _Action.reset);
    final ok = await auth.sendPasswordReset(email);
    if (!mounted) return;
    setState(() => _running = null);
    if (!ok) return;

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.mark_email_read_outlined),
        title: Text(l10n.loginResetTitle),
        content: Text(l10n.loginResetSent(email)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.got_it),
          ),
        ],
      ),
    );
  }

  Future<void> _google() async {
    final auth = context.read<AuthProvider>();
    setState(() => _running = _Action.google);
    final ok = await auth.signInWithGoogle();
    if (!mounted) return;
    setState(() => _running = null);
    if (!ok) return;
    Navigator.pushNamedAndRemoveUntil(
        context, SplashScreen.route, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = context.watch<AuthProvider>();
    final submitting = auth.isLoading && _running == _Action.submit;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PlayerHeroBanner(
                    eyebrow: l10n.loginEyebrow,
                    title: l10n.loginHeadline,
                    subtitle: l10n.loginTagline,
                    height: 226,
                  ),
                  const SizedBox(height: 26),
                  Text(
                    _creating ? l10n.loginCreateTitle : l10n.loginTitle,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    _creating ? l10n.loginCreateSubtitle : l10n.loginSubtitle,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 20),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      // One group, so a password manager fills the email and
                      // the password together.
                      child: AutofillGroup(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              l10n.loginEmailLabel,
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              key: const Key('login-email'),
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              autocorrect: false,
                              enableSuggestions: false,
                              textCapitalization: TextCapitalization.none,
                              autofillHints: const [AutofillHints.email],
                              textInputAction: TextInputAction.next,
                              onChanged: (_) {
                                if (_emailError != null) {
                                  setState(() => _emailError = null);
                                }
                              },
                              onSubmitted: (_) =>
                                  _passwordFocus.requestFocus(),
                              decoration: InputDecoration(
                                hintText: l10n.loginEmailHint,
                                prefixIcon:
                                    const Icon(Icons.mail_outline_rounded),
                                errorText: _emailError,
                                errorMaxLines: 2,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              l10n.loginPasswordLabel,
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              key: const Key('login-password'),
                              controller: _passwordController,
                              focusNode: _passwordFocus,
                              obscureText: !_showPassword,
                              autocorrect: false,
                              enableSuggestions: false,
                              autofillHints: [
                                _creating
                                    ? AutofillHints.newPassword
                                    : AutofillHints.password,
                              ],
                              textInputAction: _creating
                                  ? TextInputAction.next
                                  : TextInputAction.done,
                              onChanged: (_) {
                                if (_passwordError != null) {
                                  setState(() => _passwordError = null);
                                }
                              },
                              onSubmitted: (_) => _creating
                                  ? _confirmFocus.requestFocus()
                                  : _submit(),
                              decoration: InputDecoration(
                                prefixIcon:
                                    const Icon(Icons.lock_outline_rounded),
                                suffixIcon: IconButton(
                                  key: const Key('login-show-password'),
                                  onPressed: () => setState(
                                      () => _showPassword = !_showPassword),
                                  tooltip: _showPassword
                                      ? l10n.loginHidePassword
                                      : l10n.loginShowPassword,
                                  icon: Icon(_showPassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined),
                                ),
                                helperText:
                                    _creating ? l10n.loginPasswordHelp : null,
                                helperMaxLines: 2,
                                errorText: _passwordError,
                                errorMaxLines: 2,
                              ),
                            ),
                            if (_creating) ...[
                              const SizedBox(height: 14),
                              Text(
                                l10n.loginConfirmPasswordLabel,
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                key: const Key('login-confirm'),
                                controller: _confirmController,
                                focusNode: _confirmFocus,
                                obscureText: !_showPassword,
                                autocorrect: false,
                                enableSuggestions: false,
                                autofillHints: const [
                                  AutofillHints.newPassword
                                ],
                                textInputAction: TextInputAction.done,
                                onChanged: (_) {
                                  if (_confirmError != null) {
                                    setState(() => _confirmError = null);
                                  }
                                },
                                onSubmitted: (_) => _submit(),
                                decoration: InputDecoration(
                                  prefixIcon:
                                      const Icon(Icons.lock_outline_rounded),
                                  errorText: _confirmError,
                                  errorMaxLines: 2,
                                ),
                              ),
                            ] else
                              Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: TextButton(
                                  key: const Key('login-forgot'),
                                  onPressed:
                                      auth.isLoading ? null : _resetPassword,
                                  child: Text(l10n.loginForgotPassword),
                                ),
                              ),
                            if (auth.errorMessage != null) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFE4E3),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.error_outline,
                                        color: AppTheme.danger, size: 19),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        authErrorText(l10n, auth) ?? '',
                                        style: const TextStyle(
                                          color: Color(0xFFB42318),
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 14),
                            ElevatedButton.icon(
                              key: const Key('login-submit'),
                              onPressed: auth.isLoading ? null : _submit,
                              icon: submitting
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2, color: Colors.white),
                                    )
                                  : const Icon(Icons.arrow_forward_rounded,
                                      size: 19),
                              label: Text(_creating
                                  ? (submitting
                                      ? l10n.loginCreatingAccount
                                      : l10n.loginCreateAccount)
                                  : (submitting
                                      ? l10n.loginSigningIn
                                      : l10n.loginSignIn)),
                            ),
                            const SizedBox(height: 6),
                            // A Wrap, so the question and the button stack
                            // when a language needs more room.
                            Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  _creating
                                      ? l10n.loginHaveAccount
                                      : l10n.loginNewHere,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                          color: AppTheme.textSecondary),
                                ),
                                TextButton(
                                  key: const Key('login-switch-mode'),
                                  onPressed:
                                      auth.isLoading ? null : _switchMode,
                                  child: Text(_creating
                                      ? l10n.loginSignIn
                                      : l10n.loginCreateAccount),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      const Expanded(child: Divider()),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Text(
                          l10n.loginOr,
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),
                  const SizedBox(height: 18),
                  OutlinedButton.icon(
                    onPressed: auth.isLoading ? null : _google,
                    icon: const Icon(Icons.account_circle_outlined),
                    label: Text(l10n.loginGoogle),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    l10n.loginTerms,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondary,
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

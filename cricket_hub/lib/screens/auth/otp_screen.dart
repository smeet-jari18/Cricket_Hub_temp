import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../core/auth_error_text.dart';
import '../splash_screen.dart';
import '../../l10n/generated/app_localizations.dart';

/// Six-digit phone verification step.
class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  static const String route = '/otp';

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _otpController = TextEditingController();
  String _verificationId = '';
  String _phoneNumber = '';

  /// Seconds before "Resend code" is offered again.
  static const int _resendCooldown = 30;
  int _resendIn = _resendCooldown;
  Timer? _resendTimer;
  bool _argsRead = false;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    _resendIn = _resendCooldown;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() => _resendIn -= 1);
      if (_resendIn <= 0) timer.cancel();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null && _verificationId.isEmpty) {
      _verificationId = (args['verificationId'] ?? '') as String;
      _phoneNumber = (args['phoneNumber'] ?? '') as String;
    }
    if (_argsRead) return;
    _argsRead = true;
    if (_verificationId.isEmpty) {
      // Opened without a code request (e.g. the browser tab was refreshed):
      // there is nothing to verify here, so start again from the beginning.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.pushNamedAndRemoveUntil(
            context, SplashScreen.route, (_) => false);
      });
    }
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final l10n = AppLocalizations.of(context);
    if (_otpController.text.trim().length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.otpErrCode)),
      );
      return;
    }

    final auth = context.read<AuthProvider>();
    final ok = await auth.verifyOtp(_verificationId, _otpController.text);
    if (!mounted || !ok) return;

    // Clear Login + OTP from the stack. The splash then sends a new player
    // to profile setup and everyone else home, once the profile has loaded.
    Navigator.pushNamedAndRemoveUntil(
        context, SplashScreen.route, (_) => false);
  }

  void _resend() {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final auth = context.read<AuthProvider>();
    auth.clearError();
    auth.sendOtp(_phoneNumber, onCodeSent: (verificationId) {
      if (!mounted) return;
      setState(() {
        _verificationId = verificationId;
        _otpController.clear();
      });
      _startResendTimer();
      messenger.showSnackBar(SnackBar(content: Text(l10n.otpResent)));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.otpTitle)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
              children: [
                Container(
                  width: 66,
                  height: 66,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppTheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.sms_outlined,
                      size: 30, color: AppTheme.primary),
                ),
                const SizedBox(height: 20),
                Text(
                  l10n.otpHeadline,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.otpSentTo(_phoneNumber),
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 24),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        TextField(
                          controller: _otpController,
                          autofocus: true,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _verify(),
                          maxLength: 6,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 27,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 11,
                          ),
                          decoration: const InputDecoration(
                            hintText: '••••••',
                            counterText: '',
                          ),
                        ),
                        if (auth.errorMessage != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            authErrorText(l10n, auth) ?? '',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFFB42318),
                              fontSize: 12,
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: auth.isLoading ? null : _verify,
                          icon: auth.isLoading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.verified_outlined),
                          label: Text(auth.isLoading
                              ? l10n.otpVerifying
                              : l10n.otpVerifyContinue),
                        ),
                        const SizedBox(height: 6),
                        TextButton(
                          onPressed: _resendIn > 0 || auth.isLoading
                              ? null
                              : _resend,
                          child: Text(_resendIn > 0
                              ? l10n.otpResendIn(_resendIn)
                              : l10n.otpResend),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.otpHint,
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

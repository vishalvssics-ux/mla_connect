import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mla_connect_/navigation/main_shell.dart';
import 'package:mla_connect_/providers/auth_provider.dart';
import 'package:provider/provider.dart';

enum VerificationChannel { sms, email }

class VerifyContactScreen extends StatefulWidget {
  const VerifyContactScreen({
    super.key,
    this.initialChannel = VerificationChannel.sms,
    this.contact,
    this.purpose = 'verify_contact',
    this.maskedPhone = '+91 98201 ••••20',
    this.maskedEmail = 'n••••@nagarseva.gov.in',
    this.initialSeconds = 42,
    this.onVerify,
    this.onResend,
    this.onChangeContact,
    this.onBackToSignIn,
  });

  final VerificationChannel initialChannel;
  final String? contact;
  final String purpose;
  final String maskedPhone;
  final String maskedEmail;
  final int initialSeconds;
  final Future<void> Function(VerificationChannel channel, String code)? onVerify;
  final Future<void> Function(VerificationChannel channel)? onResend;
  final VoidCallback? onChangeContact;
  final VoidCallback? onBackToSignIn;

  @override
  State<VerifyContactScreen> createState() => _VerifyContactScreenState();
}

class _VerifyContactScreenState extends State<VerifyContactScreen> {
  static const Color _navyPrimary = Color(0xFF004A70);
  static const Color _navyDark = Color(0xFF003856);
  static const Color _surfaceSoft = Color(0xFFF3F6FA);
  static const Color _borderSoft = Color(0xFFE2E8F0);
  static const Color _textDark = Color(0xFF0F172A);
  static const Color _textMuted = Color(0xFF64748B);

  static const int _otpLength = 6;

  late VerificationChannel _channel;
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;

  Timer? _timer;
  late int _secondsRemaining;
  bool _isVerifying = false;

  @override
  void initState() {
    super.initState();
    _channel = widget.initialChannel;
    _secondsRemaining = widget.initialSeconds;
    _controllers = List.generate(_otpLength, (_) => TextEditingController());
    _focusNodes = List.generate(_otpLength, (_) => FocusNode());

    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _startTimer([int seconds = 42]) {
    _timer?.cancel();
    setState(() => _secondsRemaining = seconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining <= 1) {
        timer.cancel();
        if (mounted) setState(() => _secondsRemaining = 0);
      } else {
        if (mounted) setState(() => _secondsRemaining--);
      }
    });
  }

  String get _formattedTimer {
    final mins = (_secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final secs = (_secondsRemaining % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  String get _code => _controllers.map((c) => c.text).join();

  bool get _isCodeComplete => _code.length == _otpLength;

  void _clearCode() {
    for (final c in _controllers) {
      c.clear();
    }
    _focusNodes.first.requestFocus();
    setState(() {});
  }

  void _switchChannel(VerificationChannel newChannel) {
    if (_channel == newChannel) return;
    setState(() => _channel = newChannel);
    _clearCode();
    _startTimer(widget.initialSeconds);
  }

  String get _activeContact {
    if (widget.contact != null && widget.contact!.isNotEmpty) {
      return widget.contact!;
    }
    return _channel == VerificationChannel.sms
        ? widget.maskedPhone
        : widget.maskedEmail;
  }

  Future<void> _handleResend() async {
    if (_secondsRemaining > 0) return;
    _clearCode();
    _startTimer(widget.initialSeconds);
    if (widget.onResend != null) {
      await widget.onResend!(_channel);
      return;
    }
    final auth = context.read<AuthProvider>();
    final res = await auth.sendOtp(
      contact: _activeContact,
      channel: _channel.name,
      purpose: widget.purpose,
    );
    if (!mounted) return;
    if (res != null) {
      final devOtp = res['devOtp'];
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            devOtp != null
                ? 'New code sent to $_activeContact (Dev OTP: $devOtp)'
                : 'New verification code sent to $_activeContact',
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.errorMessage ?? 'Unable to send OTP')),
      );
    }
  }

  Future<void> _showNewPasswordDialog(String code) async {
    final newPassController = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Set new password'),
          content: TextField(
            controller: newPassController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'New password (min 8 characters)',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final newPass = newPassController.text;
                if (newPass.length < 8) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Password must have at least 8 characters'),
                    ),
                  );
                  return;
                }
                final auth = context.read<AuthProvider>();
                final ok = await auth.resetPassword(
                  contact: _activeContact,
                  channel: _channel.name,
                  code: code,
                  newPassword: newPass,
                );
                if (!mounted) return;
                if (ok) {
                  Navigator.pop(dialogContext);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Password reset successfully! Please sign in.'),
                    ),
                  );
                  Navigator.pop(context);
                  Navigator.maybePop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        auth.errorMessage ?? 'Failed to reset password',
                      ),
                    ),
                  );
                }
              },
              child: const Text('Reset password'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleVerify() async {
    if (!_isCodeComplete || _isVerifying) return;
    setState(() => _isVerifying = true);
    try {
      if (widget.onVerify != null) {
        await widget.onVerify!(_channel, _code);
        return;
      }
      if (widget.purpose == 'password_reset') {
        await _showNewPasswordDialog(_code);
        return;
      }

      final auth = context.read<AuthProvider>();
      final ok = await auth.verifyOtp(
        contact: _activeContact,
        code: _code,
        channel: _channel.name,
        purpose: widget.purpose,
      );
      if (!mounted) return;
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Verification successful')),
        );
        if (widget.purpose == 'login') {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              settings: const RouteSettings(name: MainShell.routeName),
              builder: (_) => const MainShell(),
            ),
            (route) => false,
          );
        } else {
          Navigator.maybePop(context);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(auth.errorMessage ?? 'Verification failed')),
        );
      }
    } finally {
      if (mounted) setState(() => _isVerifying = false);
    }
  }

  void _onOtpChanged(int index, String value) {
    // Handle pasting a full 6-digit code
    if (value.length > 1) {
      final digits = value.replaceAll(RegExp(r'\D'), '');
      for (var i = 0; i < _otpLength; i++) {
        _controllers[i].text = i < digits.length ? digits[i] : '';
      }
      final nextIndex = digits.length >= _otpLength ? _otpLength - 1 : digits.length;
      _focusNodes[nextIndex].requestFocus();
      setState(() {});
      return;
    }

    if (value.isNotEmpty && index < _otpLength - 1) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isSms = _channel == VerificationChannel.sms;
    final contactLabel = isSms ? 'Code sent via SMS to' : 'Code sent via Email to';
    final maskedContact = isSms ? widget.maskedPhone : widget.maskedEmail;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Top Navy Header Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [_navyPrimary, _navyDark],
                  ),
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        InkWell(
                          onTap: () => Navigator.maybePop(context),
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.14),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'NagarSeva',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Smart Local Body Portal',
                                style: TextStyle(
                                  color: Color(0xFFCBD5E1),
                                  fontSize: 13.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.16),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: Colors.white.withOpacity(0.25)),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.verified_user_outlined, color: Colors.white, size: 14),
                              SizedBox(width: 5),
                              Text(
                                'Citizen',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Verify your contact',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Enter the 6-digit verification code sent to confirm your identity and secure your citizen account.',
                      style: TextStyle(
                        color: Color(0xFFE2E8F0),
                        fontSize: 14,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),

              // Main Verification Card
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _borderSoft),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Channel Selector (Mobile SMS / Email)
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: _surfaceSoft,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: _borderSoft),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _ChannelTabButton(
                                label: 'Mobile SMS',
                                icon: Icons.smartphone_rounded,
                                selected: isSms,
                                onTap: () => _switchChannel(VerificationChannel.sms),
                              ),
                            ),
                            Expanded(
                              child: _ChannelTabButton(
                                label: 'Email',
                                icon: Icons.mail_outline_rounded,
                                selected: !isSms,
                                onTap: () => _switchChannel(VerificationChannel.email),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Contact Summary Box
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: _surfaceSoft,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: _borderSoft),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    contactLabel,
                                    style: const TextStyle(
                                      color: _textMuted,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    maskedContact,
                                    style: const TextStyle(
                                      color: _textDark,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: widget.onChangeContact ??
                                  () => _switchChannel(
                                        isSms ? VerificationChannel.email : VerificationChannel.sms,
                                      ),
                              child: const Text(
                                'Change',
                                style: TextStyle(
                                  color: _navyPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // 6-Digit OTP Input Boxes
                      const Text(
                        '6-digit verification code',
                        style: TextStyle(
                          color: _textDark,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(_otpLength, (index) {
                          final hasValue = _controllers[index].text.isNotEmpty;
                          return SizedBox(
                            width: 46,
                            height: 54,
                            child: KeyboardListener(
                              focusNode: FocusNode(),
                              onKeyEvent: (event) {
                                if (event is KeyDownEvent &&
                                    event.logicalKey == LogicalKeyboardKey.backspace &&
                                    _controllers[index].text.isEmpty &&
                                    index > 0) {
                                  _controllers[index - 1].clear();
                                  _focusNodes[index - 1].requestFocus();
                                  setState(() {});
                                }
                              },
                              child: TextField(
                                controller: _controllers[index],
                                focusNode: _focusNodes[index],
                                textAlign: TextAlign.center,
                                keyboardType: TextInputType.number,
                                maxLength: _otpLength,
                                style: const TextStyle(
                                  color: _textDark,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                decoration: InputDecoration(
                                  counterText: '',
                                  hintText: '•',
                                  hintStyle: const TextStyle(
                                    color: _textMuted,
                                    fontSize: 20,
                                  ),
                                  filled: true,
                                  fillColor: hasValue ? Colors.white : _surfaceSoft,
                                  contentPadding: EdgeInsets.zero,
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: hasValue ? _navyPrimary : _borderSoft,
                                      width: hasValue ? 1.5 : 1,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: _navyPrimary,
                                      width: 2,
                                    ),
                                  ),
                                ),
                                onChanged: (val) => _onOtpChanged(index, val),
                              ),
                            ),
                          );
                        }),
                      ),

                      const SizedBox(height: 16),

                      // Resend Timer Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _secondsRemaining > 0
                                ? 'Resend available in $_formattedTimer'
                                : 'You can request a new code now',
                            style: const TextStyle(
                              color: _textMuted,
                              fontSize: 14,
                            ),
                          ),
                          GestureDetector(
                            onTap: _secondsRemaining == 0 ? _handleResend : null,
                            child: Text(
                              'Resend code',
                              style: TextStyle(
                                color: _secondsRemaining == 0
                                    ? _navyPrimary
                                    : _navyPrimary.withOpacity(0.45),
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Primary Verify Button
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _isCodeComplete && !_isVerifying ? _handleVerify : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _navyPrimary,
                            disabledBackgroundColor: _navyPrimary.withOpacity(0.35),
                            foregroundColor: Colors.white,
                            shape: const StadiumBorder(),
                            elevation: 0,
                          ),
                          child: _isVerifying
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.4,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Verify & continue',
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Secondary Account Option
              const Text(
                'Need to use a different account?',
                style: TextStyle(color: _textMuted, fontSize: 14.5),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton(
                    onPressed: widget.onBackToSignIn ?? () => Navigator.maybePop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _navyPrimary,
                      side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.4),
                      shape: const StadiumBorder(),
                    ),
                    child: const Text(
                      'Back to sign in',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Security Footer
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.verified_user_outlined, size: 15, color: _textMuted),
                  SizedBox(width: 6),
                  Text(
                    'Encrypted citizen session • Two-factor ready',
                    style: TextStyle(color: _textMuted, fontSize: 13.5),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChannelTabButton extends StatelessWidget {
  const _ChannelTabButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? const Color(0xFF004A70) : const Color(0xFF334155),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: selected ? const Color(0xFF004A70) : const Color(0xFF334155),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
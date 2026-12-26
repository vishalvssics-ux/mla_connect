import 'package:flutter/material.dart';
import 'package:mla_connect_/email%20verification/verify_contact_screen.dart';
import 'package:mla_connect_/services/api_client.dart';
import 'package:mla_connect_/services/api_service.dart';


class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  // 0 for SMS, 1 for Email
  int _selectedMethod = 0;
  bool _isSending = false;

  final TextEditingController _phoneController =
      TextEditingController(text: '+91 98201 44120');
  final TextEditingController _emailController =
      TextEditingController(text: 'ananya@ward12.in');

  Future<void> _sendResetOtp({required bool viaEmail}) async {
    final contact = viaEmail
        ? _emailController.text.trim()
        : _phoneController.text.trim();
    if (contact.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            viaEmail
                ? 'Please enter your registered email address'
                : 'Please enter your registered mobile number',
          ),
        ),
      );
      return;
    }

    setState(() => _isSending = true);
    try {
      final res = await ApiService.sendOtp(
        contact: contact,
        channel: viaEmail ? 'email' : 'sms',
        purpose: 'password_reset',
      );
      if (!mounted) return;
      final devOtp = res['devOtp'];
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            devOtp != null
                ? 'Reset code sent to $contact (Dev OTP: $devOtp)'
                : 'Reset code sent to $contact',
          ),
        ),
      );
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => VerifyContactScreen(
            initialChannel: viaEmail
                ? VerificationChannel.email
                : VerificationChannel.sms,
            contact: contact,
            maskedPhone: _phoneController.text.trim(),
            maskedEmail: _emailController.text.trim(),
            purpose: 'password_reset',
          ),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  // Color Palette matching the UI
  static const Color primaryDarkBlue = Color(0xFF00456B);
  static const Color badgeBlue = Color(0xFF0A5C87);
  static const Color surfaceTint = Color(0xFFF3F6F9);
  static const Color borderGrey = Color(0xFFD5DCE4);
  static const Color textDark = Color(0xFF1A2129);
  static const Color textMuted = Color(0xFF5A6572);

  @override
  void dispose() {
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Top Dark Blue Header Section
            _buildHeader(context),

            // Main Content Section
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  // White Card Container
                  Container(
                    padding: const EdgeInsets.all(20.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderGrey.withOpacity(0.8)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Segmented Tab Toggle (SMS / Email)
                        _buildMethodToggle(),
                        const SizedBox(height: 24),

                        // Registered Mobile Number Section
                        _buildInputLabel('Registered mobile number'),
                        const SizedBox(height: 8),
                        _buildTextField(
                          controller: _phoneController,
                          icon: Icons.smartphone_outlined,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'We will send a 6-digit reset code to this number',
                          style: TextStyle(fontSize: 12, color: textMuted),
                        ),
                        const SizedBox(height: 16),
                        _buildPrimaryButton(
                          label: _isSending ? 'Sending...' : 'Send reset code',
                          onPressed: _isSending
                              ? () {}
                              : () => _sendResetOtp(viaEmail: false),
                        ),

                        const SizedBox(height: 24),

                        // Registered Email Address Section
                        _buildInputLabel('Registered email address'),
                        const SizedBox(height: 8),
                        _buildTextField(
                          controller: _emailController,
                          icon: Icons.mail_outline,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'We will send a secure password reset link',
                          style: TextStyle(fontSize: 12, color: textMuted),
                        ),
                        const SizedBox(height: 16),
                        _buildPrimaryButton(
                          label: _isSending ? 'Sending...' : 'Send reset link',
                          onPressed: _isSending
                              ? () {}
                              : () => _sendResetOtp(viaEmail: true),
                        ),

                        const SizedBox(height: 20),

                        // Security Notice Box
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: surfaceTint,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: borderGrey),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.history,
                                size: 20,
                                color: primaryDarkBlue,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'For your security, reset codes and links expire after 15 minutes and can only be used once.',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: textDark.withOpacity(0.85),
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Bottom Navigation Section
                  const Text(
                    'Remembered your password?',
                    style: TextStyle(
                      fontSize: 14,
                      color: textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Back to Sign In Outlined Pill Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton(
                      onPressed: () => Navigator.maybePop(context),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: borderGrey, width: 1.2),
                        shape: const StadiumBorder(),
                        foregroundColor: primaryDarkBlue,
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

                  const SizedBox(height: 20),

                  // Encrypted Footer
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(
                        Icons.verified_user_outlined,
                        size: 15,
                        color: textMuted,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Encrypted citizen session • Two-factor ready',
                        style: TextStyle(
                          fontSize: 12,
                          color: textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      color: primaryDarkBlue,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        left: 20,
        right: 20,
        bottom: 32,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top App Bar Row
          Row(
            children: [
              InkWell(
                onTap: () => Navigator.maybePop(context),
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: badgeBlue,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'NagarSeva',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Smart Local Body Portal',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              // Citizen Pill Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: badgeBlue,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: const [
                    Icon(
                      Icons.verified_user_outlined,
                      color: Colors.white,
                      size: 14,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Citizen',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),

          // Title & Subtitle
          const Text(
            'Reset your password',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontFamily: 'Georgia', // Matches the serif look in the design
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Choose how you want to receive a verification code to regain access to your citizen account.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMethodToggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: surfaceTint,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: borderGrey),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildToggleOption(
              index: 0,
              icon: Icons.sms_outlined,
              label: 'SMS',
            ),
          ),
          Expanded(
            child: _buildToggleOption(
              index: 1,
              icon: Icons.mail_outline,
              label: 'Email',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleOption({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final bool isSelected = _selectedMethod == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedMethod = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(26),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? primaryDarkBlue : textMuted,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isSelected ? primaryDarkBlue : textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
        color: textDark,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required IconData icon,
    required TextInputType keyboardType,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(fontSize: 15, color: textDark),
      decoration: InputDecoration(
        filled: true,
        fillColor: surfaceTint,
        prefixIcon: Icon(icon, color: textDark, size: 20),
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: borderGrey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: primaryDarkBlue, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildPrimaryButton({
    required String label,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryDarkBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: const StadiumBorder(),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
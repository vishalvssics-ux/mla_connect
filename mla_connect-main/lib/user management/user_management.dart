import 'package:flutter/material.dart';
import 'package:mla_connect_/main.dart';
import 'package:mla_connect_/navigation/main_shell.dart';
import 'package:mla_connect_/providers/auth_provider.dart';
import 'package:mla_connect_/services/api_client.dart';
import 'package:mla_connect_/services/api_service.dart';
import 'package:provider/provider.dart';

class CitizenProfilePage extends StatefulWidget {
  const CitizenProfilePage({super.key});

  @override
  State<CitizenProfilePage> createState() => _CitizenProfilePageState();
}

class _CitizenProfilePageState extends State<CitizenProfilePage> {
  static const Color primaryTeal = Color(0xFF064A6B);
  static const Color badgeBlue = Color(0xFF0B6396);
  static const Color fieldBg = Color(0xFFF3F5F8);
  static const Color fieldBorder = Color(0xFFE2E8F0);
  static const Color textDark = Color(0xFF0F172A);
  static const Color textMuted = Color(0xFF64748B);
  static const Color dangerRed = Color(0xFFB91C1C);
  static const Color dangerBg = Color(0xFFFDE8E4);
  static const Color dangerBorder = Color(0xFFF5B8AE);

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();

  final List<String> _wards = [
    'Ward 12 — Shivaji Nagar',
    'Ward 12 - Shivaji Nagar',
    'Ward 08 — Koregaon Park',
    'Ward 13',
    'Ward 14',
    'Ward 15',
    'Ward 15 — Kothrud',
    'Ward 19 — Viman Nagar',
  ];
  String _selectedWard = 'Ward 12 — Shivaji Nagar';
  String _citizenId = '';

  bool _passkeyEnabled = false;
  bool _twoFactorSmsEnabled = false;
  bool _showLogoutConfirm = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadProfile());
  }

  Future<void> _loadProfile() async {
    final auth = context.read<AuthProvider>();
    if (auth.user != null) {
      setState(() => _applyUser(auth.user!));
    }
    await auth.fetchProfile();
    if (!mounted) return;
    if (auth.user != null) {
      setState(() => _applyUser(auth.user!));
    }
  }

  void _applyUser(Map<String, dynamic> user) {
    _nameController.text = (user['fullName'] ?? _nameController.text).toString();
    _phoneController.text = (user['mobile'] ?? _phoneController.text).toString();
    _emailController.text = (user['email'] ?? _emailController.text).toString();
    _citizenId = (user['citizenId'] ?? _citizenId).toString();
    final ward = (user['ward'] ?? '').toString();
    if (ward.isNotEmpty) {
      if (!_wards.contains(ward)) _wards.add(ward);
      _selectedWard = ward;
    }
    _passkeyEnabled = user['passkeyEnabled'] == true;
    _twoFactorSmsEnabled = user['twoFactorSmsEnabled'] == true;
  }

  Future<void> _saveProfileChanges() async {
    setState(() => _isSaving = true);
    final auth = context.read<AuthProvider>();
    final ok = await auth.updateProfile({
      'fullName': _nameController.text.trim(),
      'mobile': _phoneController.text.trim(),
      'email': _emailController.text.trim(),
      'ward': _selectedWard,
      'passkeyEnabled': _passkeyEnabled,
      'twoFactorSmsEnabled': _twoFactorSmsEnabled,
    });
    if (!mounted) return;
    setState(() => _isSaving = false);
    if (ok) {
      _showSnack('Profile changes saved for ${_nameController.text.trim()}');
    } else {
      _showSnack(auth.errorMessage ?? 'Failed to save profile');
    }
  }

  Future<void> _openUpdatePasswordSheet() async {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            18,
            20,
            MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Update password',
                style: TextStyle(
                  color: textDark,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: currentCtrl,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Current password',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: newCtrl,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'New password (min 8 characters)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () async {
                    final auth = context.read<AuthProvider>();
                    final ok = await auth.updatePassword(
                      currentPassword: currentCtrl.text,
                      newPassword: newCtrl.text,
                    );
                    if (!mounted) return;
                    Navigator.pop(sheetCtx);
                    _showSnack(
                      ok
                          ? 'Password updated successfully'
                          : (auth.errorMessage ?? 'Failed to update password'),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryTeal,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Save new password'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  String _initialsFromName(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'AD';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildHeader(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildPersonalDetailsCard(),
                          const SizedBox(height: 18),
                          _buildSecurityCard(),
                          const SizedBox(height: 18),
                          _buildLogoutSection(),
                          const SizedBox(height: 18),
                          _buildSessionFooter(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SafeArea(
            top: false,
            child: AppBottomNavBar(selectedIndex: AppNavigation.menuTab),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: primaryTeal,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(4)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  InkWell(
                    onTap: () => Navigator.maybePop(context),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Citizen profile',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'NagarSeva Account',
                          style: TextStyle(
                            color: Color(0xFFB8D4E3),
                            fontSize: 13.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: badgeBlue,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.verified_user_outlined, color: Colors.white, size: 14),
                        SizedBox(width: 5),
                        Text(
                          'Verified',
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
              const SizedBox(height: 22),
              Row(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _initialsFromName(_nameController.text),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ValueListenableBuilder<TextEditingValue>(
                          valueListenable: _nameController,
                          builder: (context, value, _) => Text(
                            value.text.trim().isEmpty ? 'Citizen' : value.text.trim(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$_selectedWard  •  ID: $_citizenId',
                          style: const TextStyle(
                            color: Color(0xFFCCE1EC),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: fieldBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildPersonalDetailsCard() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Personal & contact details',
            style: TextStyle(
              color: textDark,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          _buildFieldLabel('Full name'),
          _buildTextInput(
            controller: _nameController,
            icon: Icons.person_outline,
            hint: 'Enter full name',
          ),
          const SizedBox(height: 14),
          _buildFieldLabel('Mobile number', statusText: 'Verified'),
          _buildTextInput(
            controller: _phoneController,
            icon: Icons.smartphone_outlined,
            hint: '+91 XXXXX XXXXX',
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 14),
          _buildFieldLabel('Email address', statusText: 'Verified'),
          _buildTextInput(
            controller: _emailController,
            icon: Icons.email_outlined,
            hint: 'name@example.in',
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 14),
          _buildFieldLabel('Ward or locality'),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: fieldBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: fieldBorder),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedWard,
                isExpanded: true,
                icon: const Icon(Icons.keyboard_arrow_down, color: textMuted),
                style: const TextStyle(color: textDark, fontSize: 14),
                items: _wards
                    .map(
                      (ward) => DropdownMenuItem<String>(
                        value: ward,
                        child: Row(
                          children: [
                            const Icon(Icons.location_on_outlined, color: textMuted, size: 18),
                            const SizedBox(width: 10),
                            Expanded(child: Text(ward, overflow: TextOverflow.ellipsis)),
                          ],
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedWard = value);
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _saveProfileChanges,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryTeal,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                _isSaving ? 'Saving...' : 'Save profile changes',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label, {String? statusText}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: textDark,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (statusText != null)
            Text(
              statusText,
              style: const TextStyle(
                color: badgeBlue,
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTextInput({
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: textDark, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: textMuted),
        prefixIcon: Icon(icon, color: textMuted, size: 18),
        filled: true,
        fillColor: fieldBg,
        contentPadding: const EdgeInsets.symmetric(vertical: 13, horizontal: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: fieldBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: primaryTeal, width: 1.4),
        ),
      ),
    );
  }

  Widget _buildSecurityCard() {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Security & authentication',
            style: TextStyle(
              color: textDark,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          _buildSecurityToggleRow(
            icon: Icons.fingerprint,
            title: 'Passkey & biometric login',
            subtitle: 'Unlock quickly on this device',
            value: _passkeyEnabled,
            onChanged: (val) async {
              setState(() => _passkeyEnabled = val);
              try {
                await ApiService.updateProfile({'passkeyEnabled': val});
              } catch (_) {}
            },
          ),
          const Divider(height: 24, color: fieldBorder),
          _buildSecurityToggleRow(
            icon: Icons.chat_bubble_outline,
            title: 'Two-factor SMS verification',
            subtitle: 'Require OTP on new devices',
            value: _twoFactorSmsEnabled,
            onChanged: (val) async {
              setState(() => _twoFactorSmsEnabled = val);
              try {
                await ApiService.updateProfile({'twoFactorSmsEnabled': val});
              } catch (_) {}
            },
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton.icon(
              onPressed: _openUpdatePasswordSheet,
              icon: const Icon(Icons.history, size: 18, color: primaryTeal),
              label: const Text(
                'Update password',
                style: TextStyle(
                  color: primaryTeal,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFCBD5E1)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityToggleRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        Icon(icon, color: primaryTeal, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: textDark,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(color: textMuted, fontSize: 13.5),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeTrackColor: primaryTeal,
          thumbColor: WidgetStateProperty.all(Colors.white),
        ),
      ],
    );
  }

  Widget _buildLogoutSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 46,
          child: OutlinedButton.icon(
            onPressed: () => setState(() => _showLogoutConfirm = true),
            icon: const Icon(Icons.logout, color: dangerRed, size: 18),
            label: const Text(
              'Log out of NagarSeva',
              style: TextStyle(
                color: dangerRed,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.white,
              side: const BorderSide(color: dangerBorder),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
        if (_showLogoutConfirm) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: dangerBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: dangerBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'End your current citizen session on this device?',
                  style: TextStyle(
                    color: dangerRed,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 38,
                        child: OutlinedButton(
                          onPressed: () => setState(() => _showLogoutConfirm = false),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: textDark,
                            side: const BorderSide(color: Color(0xFFE2C5C0)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text(
                            'Cancel',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SizedBox(
                        height: 38,
                        child: ElevatedButton(
                          onPressed: () async {
                            setState(() => _showLogoutConfirm = false);
                            await ApiService.logout();
                            if (!mounted) return;
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (_) => const LoginScreen(),
                              ),
                              (route) => false,
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: dangerRed,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text(
                            'Confirm log out',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSessionFooter() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.verified_user_outlined, size: 13, color: textMuted),
        SizedBox(width: 6),
        Flexible(
          child: Text(
            'Encrypted citizen session  •  Two-factor ready',
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: textMuted, fontSize: 13.5),
          ),
        ),
      ],
    );
  }
}
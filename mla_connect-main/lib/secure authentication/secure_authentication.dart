import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mla_connect_/navigation/main_shell.dart';
import 'package:mla_connect_/services/api_client.dart';
import 'package:mla_connect_/services/api_service.dart';



class DeviceSession {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isCurrent;

  const DeviceSession({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.isCurrent = false,
  });
}

class SecureAuthenticationPage extends StatefulWidget {
  const SecureAuthenticationPage({super.key});

  @override
  State<SecureAuthenticationPage> createState() =>
      _SecureAuthenticationPageState();
}

class _SecureAuthenticationPageState extends State<SecureAuthenticationPage> {
  // Color palette matching the screen
  static const Color _navyPrimary = Color(0xFF06466C);
  static const Color _navyPill = Color(0xFF135982);
  static const Color _surfaceWhite = Color(0xFFFFFFFF);
  static const Color _softLavenderBg = Color(0xFFEAE8FC);
  static const Color _lavenderAccent = Color(0xFF6B5CE7);
  static const Color _slateTint = Color(0xFFF1F3F9);
  static const Color _borderLight = Color(0xFFE2E6EE);
  static const Color _textDark = Color(0xFF0F172A);
  static const Color _textMuted = Color(0xFF64748B);
  static const Color _revokeRed = Color(0xFFC62828);

  bool _isPasskeyTab = true;

  final List<TextEditingController> _pinControllers =
      List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _pinFocusNodes = List.generate(4, (_) => FocusNode());

  List<DeviceSession> _sessions = [
    const DeviceSession(
      id: 'pixel-8',
      title: 'Pixel 8 • Ward 12',
      subtitle: 'This device • Active now',
      icon: Icons.smartphone_rounded,
      isCurrent: true,
    ),
    const DeviceSession(
      id: 'chrome-win',
      title: 'Chrome on Windows',
      subtitle: 'Pune • 2 days ago',
      icon: Icons.laptop_windows_rounded,
      isCurrent: false,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    try {
      final res = await ApiService.getSessions();
      final list = (res['sessions'] as List<dynamic>?) ?? [];
      if (!mounted || list.isEmpty) return;
      setState(() {
        _sessions = list.map((raw) {
          final item = raw as Map<String, dynamic>;
          final platform = (item['platform'] ?? 'android').toString();
          final isCurrent = item['isCurrent'] == true;
          final location = (item['location'] ?? 'Ward 12').toString();
          return DeviceSession(
            id: (item['id'] ?? item['_id'] ?? '').toString(),
            title: (item['deviceName'] ?? 'Device').toString(),
            subtitle: isCurrent
                ? 'This device • Active now'
                : '$location • Active session',
            icon: platform == 'windows' || platform == 'web' || platform == 'macos'
                ? Icons.laptop_windows_rounded
                : Icons.smartphone_rounded,
            isCurrent: isCurrent,
          );
        }).toList();
      });
    } catch (_) {
      // Keep fallback sessions if offline
    }
  }

  @override
  void dispose() {
    for (final c in _pinControllers) {
      c.dispose();
    }
    for (final f in _pinFocusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _enteredPin =>
      _pinControllers.map((controller) => controller.text).join();

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> _handlePasskeyVerify() async {
    try {
      final res = await ApiService.verifyPasskey();
      _showSnack(
        (res['message'] as String?) ??
            'Biometric passkey verified for citizen session.',
      );
      await _loadSessions();
    } on ApiException catch (e) {
      _showSnack(e.message);
    }
  }

  Future<void> _handlePinUnlock() async {
    if (_enteredPin.length < 4) {
      _showSnack('Please enter your 4-digit civic PIN.');
      return;
    }
    try {
      final res = await ApiService.verifyCivicPin(_enteredPin);
      _showSnack(
        (res['message'] as String?) ?? 'Unlocked session with civic PIN.',
      );
    } on ApiException catch (e) {
      _showSnack(e.message);
    }
  }

  Future<void> _revokeSession(DeviceSession session) async {
    try {
      await ApiService.revokeSession(session.id);
      if (!mounted) return;
      setState(() {
        _sessions = _sessions.where((s) => s.id != session.id).toList();
      });
      _showSnack('Revoked session: ${session.title}');
    } on ApiException catch (e) {
      _showSnack(e.message);
    }
  }

  Future<void> _signOutOtherDevices() async {
    try {
      await ApiService.signOutOtherDevices();
      if (!mounted) return;
      setState(() {
        _sessions = _sessions.where((s) => s.isCurrent).toList();
      });
      _showSnack('Signed out of all other devices.');
    } on ApiException catch (e) {
      _showSnack(e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool hasOtherSessions = _sessions.any((s) => !s.isCurrent);

    return Scaffold(
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildTopNavyHeader(context),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildAuthMethodCard(),
                              const SizedBox(height: 16),
                              _buildActiveSessionsCard(hasOtherSessions),
                              const SizedBox(height: 18),
                              _buildSecurityFooter(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const AppBottomNavBar(selectedIndex: AppNavigation.menuTab),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopNavyHeader(BuildContext context) {
    final double topInset = MediaQuery.of(context).padding.top;

    return Container(
      padding: EdgeInsets.fromLTRB(18, topInset + 14, 18, 24),
      decoration: const BoxDecoration(
        color: _navyPrimary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Material(
                color: Colors.white.withValues(alpha: 0.14),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.maybePop(context),
                  child: const SizedBox(
                    width: 38,
                    height: 38,
                    child: Icon(
                      Icons.arrow_back_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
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
                        letterSpacing: -0.2,
                      ),
                    ),
                    SizedBox(height: 1),
                    Text(
                      'Smart Local Body Portal',
                      style: TextStyle(
                        color: Color(0xFFC4DCEB),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(
                  color: _navyPill,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.16),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      color: Color(0xFF9EE0C8),
                      size: 14,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'Protected',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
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
            'Secure authentication',
            style: TextStyle(
              fontFamily: 'Georgia',
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w500,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Verify your identity with a device passkey or 4-digit civic PIN, and review trusted sessions.',
            style: TextStyle(
              color: Color(0xFFD2E5F0),
              fontSize: 13.5,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuthMethodCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surfaceWhite,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _borderLight),
        boxShadow: [
          BoxShadow(
            color: _textDark.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSegmentedToggle(),
          const SizedBox(height: 22),
          if (_isPasskeyTab) _buildPasskeySection(),
          const SizedBox(height: 18),
          const Text(
            'Enter 4-digit civic PIN',
            style: TextStyle(
              color: _textDark,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          _buildPinInputsRow(),
          const SizedBox(height: 16),
          SizedBox(
            height: 46,
            child: ElevatedButton(
              onPressed: _handlePinUnlock,
              style: ElevatedButton.styleFrom(
                backgroundColor: _navyPrimary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                textStyle: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: const Text('Unlock with PIN'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentedToggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _slateTint,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentTabButton(
              label: 'Passkey',
              selected: _isPasskeyTab,
              onTap: () => setState(() => _isPasskeyTab = true),
            ),
          ),
          Expanded(
            child: _SegmentTabButton(
              label: '4-Digit PIN',
              selected: !_isPasskeyTab,
              onTap: () {
                setState(() => _isPasskeyTab = false);
                _pinFocusNodes.first.requestFocus();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasskeySection() {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: const BoxDecoration(
            color: _softLavenderBg,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.fingerprint_rounded,
            color: _lavenderAccent,
            size: 32,
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Biometric passkey ready',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _textDark,
            fontSize: 16.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Use your fingerprint or face unlock to confirm your citizen session.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _textMuted,
            fontSize: 13.5,
            height: 1.38,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 46,
          child: ElevatedButton(
            onPressed: _handlePasskeyVerify,
            style: ElevatedButton.styleFrom(
              backgroundColor: _navyPrimary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              textStyle: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: const Text('Verify with passkey'),
          ),
        ),
      ],
    );
  }

  Widget _buildPinInputsRow() {
    return Row(
      children: List.generate(4, (index) {
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: index < 3 ? 10 : 0),
            child: SizedBox(
              height: 50,
              child: TextField(
                controller: _pinControllers[index],
                focusNode: _pinFocusNodes[index],
                textAlign: TextAlign.center,
                obscureText: true,
                obscuringCharacter: '•',
                keyboardType: TextInputType.number,
                maxLength: 1,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: _textDark,
                ),
                decoration: InputDecoration(
                  counterText: '',
                  filled: true,
                  fillColor: _slateTint,
                  hintText: '•',
                  hintStyle: const TextStyle(
                    color: _textDark,
                    fontSize: 18,
                  ),
                  contentPadding: EdgeInsets.zero,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: _navyPrimary,
                      width: 1.5,
                    ),
                  ),
                ),
                onChanged: (value) {
                  if (value.isNotEmpty && index < 3) {
                    _pinFocusNodes[index + 1].requestFocus();
                  } else if (value.isEmpty && index > 0) {
                    _pinFocusNodes[index - 1].requestFocus();
                  }
                },
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildActiveSessionsCard(bool hasOtherSessions) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surfaceWhite,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _borderLight),
        boxShadow: [
          BoxShadow(
            color: _textDark.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Active sessions',
                style: TextStyle(
                  color: _textDark,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${_sessions.length} ${_sessions.length == 1 ? 'device' : 'devices'}',
                style: const TextStyle(
                  color: _textMuted,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ..._sessions.map(
            (session) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _SessionTile(
                session: session,
                onRevoke: () => _revokeSession(session),
              ),
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 44,
            child: OutlinedButton(
              onPressed: hasOtherSessions ? _signOutOtherDevices : null,
              style: OutlinedButton.styleFrom(
                foregroundColor: _navyPrimary,
                disabledForegroundColor: _textMuted,
                side: const BorderSide(color: _borderLight),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                textStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: const Text('Sign out other devices'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityFooter() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.shield_outlined,
          size: 15,
          color: _textMuted,
        ),
        SizedBox(width: 6),
        Flexible(
          child: Text(
            'Encrypted citizen session • Two-factor ready',
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: _textMuted,
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _SegmentTabButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentTabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: selected
                ? const Color(0xFF06466C)
                : const Color(0xFF475569),
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _SessionTile extends StatelessWidget {
  final DeviceSession session;
  final VoidCallback onRevoke;

  const _SessionTile({
    required this.session,
    required this.onRevoke,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F3F9),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            session.icon,
            color: const Color(0xFF334155),
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.title,
                  style: const TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  session.subtitle,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (session.isCurrent)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFE2DEFA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Current',
                style: TextStyle(
                  color: Color(0xFF5A4BDA),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          else
            TextButton(
              onPressed: onRevoke,
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFC62828),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                textStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text('Revoke'),
            ),
        ],
      ),
    );
  }
}
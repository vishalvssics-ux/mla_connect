import 'package:flutter/material.dart';
import 'package:mla_connect_/logout%20page/logout_page.dart';
import 'package:mla_connect_/navigation/main_shell.dart';
import 'package:mla_connect_/notification/notification_page.dart';
import 'package:mla_connect_/providers/auth_provider.dart';
import 'package:mla_connect_/providers/dashboard_provider.dart';
import 'package:mla_connect_/secure%20authentication/secure_authentication.dart';
import 'package:mla_connect_/services/api_service.dart';
import 'package:mla_connect_/user%20management/user_management.dart';
import 'package:provider/provider.dart';



class UserProfilePage extends StatefulWidget {
  const UserProfilePage({super.key});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  static const Color _deepTeal = Color(0xFF064E78);
  static const Color _deepTealDark = Color(0xFF043D5E);
  static const Color _badgeTeal = Color(0xFF0D6291);
  static const Color _pageBg = Color(0xFFF6F7FA);
  static const Color _cardBg = Colors.white;
  static const Color _borderColor = Color(0xFFE4E8EF);
  static const Color _textPrimary = Color(0xFF1F2937);
  static const Color _textSecondary = Color(0xFF6B7280);
  static const Color _dangerRed = Color(0xFFC61D1D);

  String _fullName = '';
  String _citizenId = '';
  String _phone = '';
  String _email = '';
  String _wardLocation = '';
  int _complaintsCount = 0;
  int _resolvedCount = 0;
  int _schemesCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _hydrateFromProvider();
      _loadProfile();
    });
  }

  void _hydrateFromProvider() {
    final auth = context.read<AuthProvider>();
    final cached = auth.user;
    if (cached != null) {
      setState(() {
        _fullName = (cached['fullName'] ?? '').toString();
        _citizenId = (cached['citizenId'] ?? '').toString();
        _phone = (cached['mobile'] ?? '').toString();
        _email = (cached['email'] ?? '').toString();
        _wardLocation = (cached['ward'] ?? '').toString();
      });
    }
  }

  Future<void> _loadProfile() async {
    try {
      final res = await ApiService.getProfile();
      if (!mounted) return;
      final user = res['user'] as Map<String, dynamic>?;
      final stats = res['stats'] as Map<String, dynamic>?;
      setState(() {
        if (user != null) {
          _fullName = (user['fullName'] ?? '').toString();
          _citizenId = (user['citizenId'] ?? '').toString();
          _phone = (user['mobile'] ?? '').toString();
          _email = (user['email'] ?? '').toString();
          _wardLocation = (user['ward'] ?? '').toString();
        }
        if (stats != null) {
          _complaintsCount = (stats['complaints'] as num?)?.toInt() ?? 0;
          _resolvedCount = (stats['resolved'] as num?)?.toInt() ?? 0;
          _schemesCount = (stats['schemes'] as num?)?.toInt() ?? 0;
        }
      });
      await context.read<AuthProvider>().fetchProfile();
    } catch (_) {
      // Keep provider cached state if request fails
    }
  }

  String get _initials {
    final parts = _fullName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'NS';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  void _openEditContactSheet(BuildContext context) {
    final phoneController = TextEditingController(text: _phone);
    final emailController = TextEditingController(text: _email);
    final wardController = TextEditingController(text: _wardLocation);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            18,
            20,
            MediaQuery.of(sheetContext).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Edit contact & ward',
                style: TextStyle(
                  color: _textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Phone number',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Email address',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: wardController,
                decoration: InputDecoration(
                  labelText: 'Ward & locality',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () async {
                    final newPhone = phoneController.text.trim();
                    final newEmail = emailController.text.trim();
                    final newWard = wardController.text.trim();
                    final auth = context.read<AuthProvider>();
                    final ok = await auth.updateProfile({
                      if (newPhone.isNotEmpty) 'mobile': newPhone,
                      if (newEmail.isNotEmpty) 'email': newEmail,
                      if (newWard.isNotEmpty) 'ward': newWard,
                    });
                    if (!mounted) return;
                    if (ok) {
                      setState(() {
                        if (newPhone.isNotEmpty) _phone = newPhone;
                        if (newEmail.isNotEmpty) _email = newEmail;
                        if (newWard.isNotEmpty) _wardLocation = newWard;
                      });
                      Navigator.pop(sheetContext);
                      _showSnack(context, 'Contact & ward details updated');
                    } else {
                      Navigator.pop(sheetContext);
                      _showSnack(
                        context,
                        auth.errorMessage ?? 'Failed to update profile',
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _deepTeal,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  child: const Text(
                    'Save changes',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FA),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: double.infinity),
            child: Container(
              margin: EdgeInsets.zero,
              decoration: BoxDecoration(
                color: _pageBg,
                borderRadius: BorderRadius.zero,
                boxShadow: const [],
              ),
              clipBehavior: Clip.none,
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildProfileHeader(context),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                            child: Column(
                              children: [
                                _buildStatsRow(context),
                                const SizedBox(height: 14),
                                _buildContactWardCard(context),
                                const SizedBox(height: 14),
                                _buildSettingsMenuCard(context),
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
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_deepTeal, _deepTealDark],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InkWell(
                onTap: () => Navigator.maybePop(context),
                borderRadius: BorderRadius.circular(999),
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
                    size: 17,
                  ),
                ),
              ),
              const SizedBox(width: 11),
              const Expanded(
                child: Text(
                  'User profile',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: _badgeTeal,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.verified_outlined,
                      color: Color(0xFF9CD3F5),
                      size: 13,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Verified',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.35),
                    width: 1.5,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  _initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _fullName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w500,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$_wardLocation \u2022 ID: $_citizenId',
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        color: Color(0xFFCDE1EE),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context) {
    final stats = [
      (
        count: _complaintsCount.toString().padLeft(2, '0'),
        label: 'Complaints',
        onTap: () =>
            AppNavigation.switchTab(context, AppNavigation.complaintsTab),
      ),
      (
        count: _resolvedCount.toString().padLeft(2, '0'),
        label: 'Resolved',
        onTap: () => _showSnack(
          context,
          '${_resolvedCount.toString().padLeft(2, '0')} resolved grievances',
        ),
      ),
      (
        count: _schemesCount.toString().padLeft(2, '0'),
        label: 'Schemes',
        onTap: () =>
            AppNavigation.switchTab(context, AppNavigation.schemesTab),
      ),
    ];

    return Row(
      children: List.generate(stats.length, (index) {
        final stat = stats[index];
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: index == stats.length - 1 ? 0 : 10,
            ),
            child: Material(
              color: _cardBg,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                onTap: stat.onTap,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _borderColor),
                  ),
                  child: Column(
                    children: [
                      Text(
                        stat.count,
                        style: const TextStyle(
                          color: _deepTeal,
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        stat.label,
                        style: const TextStyle(
                          color: _textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildContactWardCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Contact & ward',
                style: TextStyle(
                  color: _textPrimary,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              GestureDetector(
                onTap: () => _openEditContactSheet(context),
                child: const Text(
                  'Edit',
                  style: TextStyle(
                    color: _deepTeal,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _ContactInfoRow(
            icon: Icons.smartphone_outlined,
            text: _phone,
            isMonospace: true,
          ),
          const SizedBox(height: 10),
          _ContactInfoRow(
            icon: Icons.mail_outline_rounded,
            text: _email,
          ),
          const SizedBox(height: 10),
          _ContactInfoRow(
            icon: Icons.location_on_outlined,
            text: _wardLocation,
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsMenuCard(BuildContext context) {
    final items = [
      (
        icon: Icons.person_outline_rounded,
        title: 'Profile & ward settings',
        isDestructive: false,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const CitizenProfilePage(),
          ),
        ),
      ),
      (
        icon: Icons.shield_outlined,
        title: 'Passkey & 2FA security',
        isDestructive: false,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const SecureAuthenticationPage(),
          ),
        ),
      ),
      (
        icon: Icons.notifications_none_rounded,
        title: 'Notification preferences',
        isDestructive: false,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const NotificationsPage(),
          ),
        ),
      ),
      (
        icon: Icons.logout_rounded,
        title: 'Log out',
        isDestructive: true,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const LogoutPage(),
          ),
        ),
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        children: List.generate(items.length, (index) {
          final item = items[index];
          final isLast = index == items.length - 1;
          final color = item.isDestructive ? _dangerRed : _textPrimary;

          return Column(
            children: [
              InkWell(
                onTap: item.onTap,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(index == 0 ? 14 : 0),
                  bottom: Radius.circular(isLast ? 14 : 0),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13.5,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        item.icon,
                        size: 18,
                        color: item.isDestructive
                            ? _dangerRed
                            : const Color(0xFF374151),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item.title,
                          style: TextStyle(
                            color: color,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 19,
                        color: item.isDestructive
                            ? _dangerRed
                            : const Color(0xFF9CA3AF),
                      ),
                    ],
                  ),
                ),
              ),
              if (!isLast) const Divider(height: 1, color: _borderColor),
            ],
          );
        }),
      ),
    );
  }

}

class _ContactInfoRow extends StatelessWidget {
  const _ContactInfoRow({
    required this.icon,
    required this.text,
    this.isMonospace = false,
  });

  final IconData icon;
  final String text;
  final bool isMonospace;

  static const Color _deepTeal = Color(0xFF064E78);
  static const Color _textPrimary = Color(0xFF1F2937);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: _deepTeal),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontFamily: isMonospace ? 'monospace' : null,
              color: _textPrimary,
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
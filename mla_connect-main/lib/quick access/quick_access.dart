import 'package:flutter/material.dart';
import 'package:mla_connect_/providers/auth_provider.dart';
import 'package:mla_connect_/providers/dashboard_provider.dart';
import 'package:mla_connect_/providers/notification_provider.dart';
import 'package:mla_connect_/widgets/app_page_header.dart';
import 'package:provider/provider.dart';
import 'package:mla_connect_/emergency%20contact/emergency_contact.dart';
import 'package:mla_connect_/important%20message/important_message.dart';
import 'package:mla_connect_/logout%20page/logout_page.dart';
import 'package:mla_connect_/mla%20programmes/mla_programmes.dart';
import 'package:mla_connect_/navigation/main_shell.dart';
import 'package:mla_connect_/notification/notification_page.dart';
import 'package:mla_connect_/scholarship%20page/scholarship_page.dart';
import 'package:mla_connect_/secure%20authentication/secure_authentication.dart';
import 'package:mla_connect_/services/api_client.dart';
import 'package:mla_connect_/toofan%20alert/toofan_alert.dart';
import 'package:mla_connect_/upcoming%20event/upcoming_event.dart';
import 'package:mla_connect_/user%20profile/user_profile.dart';



class QuickAccessMenuPage extends StatefulWidget {
  const QuickAccessMenuPage({super.key});

  @override
  State<QuickAccessMenuPage> createState() => _QuickAccessMenuPageState();
}

class _QuickAccessMenuPageState extends State<QuickAccessMenuPage> {
  static const Color _deepTeal = Color(0xFF064E78);
  static const Color _deepTealDark = Color(0xFF043D5E);
  static const Color _pageBg = Color(0xFFF6F7FA);
  static const Color _cardBg = Colors.white;
  static const Color _borderColor = Color(0xFFE4E8EF);
  static const Color _textPrimary = Color(0xFF1F2937);
  static const Color _textSecondary = Color(0xFF6B7280);
  static const Color _iconTileBg = Color(0xFFE3E2FC);
  static const Color _sosBg = Color(0xFFFCE8E8);
  static const Color _sosBorder = Color(0xFFF5B5B5);
  static const Color _sosRed = Color(0xFFC61D1D);

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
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
                          _buildHeader(context),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Civic services',
                                  style: TextStyle(
                                    color: _textPrimary,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                _buildCivicServicesGrid(context),
                                const SizedBox(height: 22),
                                const Text(
                                  'Account & alerts',
                                  style: TextStyle(
                                    color: _textPrimary,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                _buildAccountAlertsCard(context),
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

  Widget _buildHeader(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DashboardTopBar(showNotificationBell: true),
        DashboardBannerCard(
          title: 'Quick access menu',
          subtitle:
              'Jump directly to civic services, emergency helplines, and account settings.',
          icon: Icons.grid_view_rounded,
        ),
      ],
    );
  }

  Widget _buildCivicServicesGrid(BuildContext context) {
    final announcementsCount =
        context.watch<DashboardProvider>().announcements.length;
    final tiles = [
      _ServiceTileData(
        icon: Icons.campaign_rounded,
        iconColor: const Color(0xFF0A4DA2),
        iconBgColor: const Color(0xFFE0F2FE),
        title: 'Announcements',
        subtitle: announcementsCount > 0
            ? '$announcementsCount active notices'
            : 'Ward civic notices',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const ImportantAnnouncementsPage(),
          ),
        ),
      ),
      _ServiceTileData(
        icon: Icons.event_available_rounded,
        iconColor: const Color(0xFF6D28D9),
        iconBgColor: const Color(0xFFEDE9FE),
        title: 'Upcoming events',
        subtitle: 'Townhalls & camps',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const UpcomingEventsPage(),
          ),
        ),
      ),
      _ServiceTileData(
        icon: Icons.emergency_rounded,
        iconColor: const Color(0xFFDC2626),
        iconBgColor: const Color(0xFFFEE2E2),
        title: 'Emergency SOS',
        subtitle: '24x7 helplines',
        isEmergency: true,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const EmergencyContactsPage(),
          ),
        ),
      ),
      _ServiceTileData(
        icon: Icons.account_balance_wallet_rounded,
        iconColor: const Color(0xFF15803D),
        iconBgColor: const Color(0xFFDCFCE7),
        title: 'Govt schemes',
        subtitle: 'Welfare benefits',
        onTap: () =>
            AppNavigation.switchTab(context, AppNavigation.schemesTab),
      ),
      _ServiceTileData(
        icon: Icons.school_rounded,
        iconColor: const Color(0xFF0A4DA2),
        iconBgColor: const Color(0xFFDBEAFE),
        title: 'Scholarships',
        subtitle: 'Student grants',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const ScholarshipsPage(),
          ),
        ),
      ),
      _ServiceTileData(
        icon: Icons.groups_rounded,
        iconColor: const Color(0xFFD97706),
        iconBgColor: const Color(0xFFFEF3C7),
        title: 'MLA programmes',
        subtitle: 'Ward initiatives',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const MlaProgrammesPage(),
          ),
        ),
      ),
      _ServiceTileData(
        icon: Icons.shield_rounded,
        iconColor: const Color(0xFFDC2626),
        iconBgColor: const Color(0xFFFEE2E2),
        title: 'Toofan alert',
        subtitle: 'Raise Your Voice, Stop the Drugs',
        isEmergency: true,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const ToofanAlertPage(),
          ),
        ),
      ),
    ];

    return Column(
      children: List.generate(tiles.length, (index) {
        return Padding(
          padding: EdgeInsets.only(bottom: index == tiles.length - 1 ? 0 : 10),
          child: _buildServiceTile(tiles[index]),
        );
      }),
    );
  }

  Widget _buildServiceTile(_ServiceTileData item) {
    final bgColor = item.isEmergency ? _sosBg : _cardBg;
    final borderColor = item.isEmergency ? _sosBorder : _borderColor;
    final titleColor = item.isEmergency ? _sosRed : _textPrimary;
    final subtitleColor = item.isEmergency ? _sosRed : _textSecondary;

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: item.iconBgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(item.icon, color: item.iconColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: titleColor,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: subtitleColor,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: item.isEmergency ? _sosRed : const Color(0xFF9CA3AF),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAccountAlertsCard(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final dashboard = context.watch<DashboardProvider>();
    final userName = auth.fullName.isNotEmpty ? auth.fullName : 'Citizen';
    final userWard = auth.ward.isNotEmpty ? auth.ward : 'Ward not set';
    final unread = dashboard.unreadNotifications;
    final rows = [
      _AccountRowData(
        icon: Icons.person_outline_rounded,
        title: 'User profile',
        subtitle: '$userName \u2022 $userWard',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const UserProfilePage(),
          ),
        ),
      ),
      _AccountRowData(
        icon: Icons.notifications_none_rounded,
        title: 'Notifications',
        subtitle: '$unread unread ward alerts',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const NotificationsPage(),
          ),
        ),
      ),
      _AccountRowData(
        icon: Icons.shield_outlined,
        title: 'Secure authentication',
        subtitle: 'Passkey & 2FA active',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const SecureAuthenticationPage(),
          ),
        ),
      ),
      _AccountRowData(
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
        children: List.generate(rows.length, (index) {
          final row = rows[index];
          final isLast = index == rows.length - 1;
          final color = row.isDestructive ? _sosRed : _textPrimary;

          return Column(
            children: [
              InkWell(
                onTap: row.onTap,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(index == 0 ? 14 : 0),
                  bottom: Radius.circular(isLast ? 14 : 0),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        row.icon,
                        size: 18,
                        color: row.isDestructive ? _sosRed : const Color(0xFF374151),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              row.title,
                              style: TextStyle(
                                color: color,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (row.subtitle != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                row.subtitle!,
                                style: const TextStyle(
                                  color: _textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 19,
                        color: row.isDestructive ? _sosRed : const Color(0xFF9CA3AF),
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

class _ServiceTileData {
  const _ServiceTileData({
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isEmergency = false,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isEmergency;
}

class _AccountRowData {
  const _AccountRowData({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.isDestructive = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool isDestructive;
}

class _HeaderCircleButton extends StatelessWidget {
  const _HeaderCircleButton({
    required this.icon,
    required this.onTap,
    this.showDot = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 17),
          ),
          if (showDot)
            Positioned(
              top: 5,
              right: 6,
              child: Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: Color(0xFFE0522B),
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:mla_connect_/providers/auth_provider.dart';
import 'package:mla_connect_/providers/dashboard_provider.dart';
import 'package:mla_connect_/providers/notification_provider.dart';
import 'package:provider/provider.dart';
import 'package:mla_connect_/emergency%20contact/emergency_contact.dart';
import 'package:mla_connect_/event%20&%20date/event_date.dart';
import 'package:mla_connect_/important%20message/important_message.dart';
import 'package:mla_connect_/logout%20page/logout_page.dart';
import 'package:mla_connect_/mla%20contact/mla_contact.dart';
import 'package:mla_connect_/mla%20programmes/mla_programmes.dart';
import 'package:mla_connect_/navigation/main_shell.dart';
import 'package:mla_connect_/notification/notification_page.dart';
import 'package:mla_connect_/scholarship%20page/scholarship_page.dart';
import 'package:mla_connect_/secure%20authentication/secure_authentication.dart';
import 'package:mla_connect_/services/api_client.dart';
import 'package:mla_connect_/toofan%20alert/toofan_alert.dart';
import 'package:mla_connect_/upcoming%20event/upcoming_event.dart';
import 'package:mla_connect_/user%20profile/user_profile.dart';
import 'package:mla_connect_/voice%20complaint/voice_complaint.dart';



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
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.account_balance,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 11),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NagarSeva',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Ward 12 \u2022 Shivaji Nagar',
                      style: TextStyle(
                        color: Color(0xFFC7DFEE),
                        fontSize: 13,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              _HeaderCircleButton(
                icon: Icons.accessibility_new_rounded,
                onTap: () => _showSnack(context, 'Accessibility options opened'),
              ),
              const SizedBox(width: 8),
              _HeaderCircleButton(
                icon: Icons.notifications_none_rounded,
                showDot: true,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const NotificationsPage(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Quick access menu',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Jump directly to civic services, emergency helplines, and account settings.',
            style: TextStyle(
              color: Color(0xFFCDE1EE),
              fontSize: 13.5,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCivicServicesGrid(BuildContext context) {
    final tiles = [
      _ServiceTileData(
        icon: Icons.add_circle_outline_rounded,
        title: 'File complaint',
        subtitle: 'Report ward issue',
        onTap: () =>
            AppNavigation.switchTab(context, AppNavigation.complaintsTab),
      ),
      _ServiceTileData(
        icon: Icons.campaign_outlined,
        title: 'Announcements',
        subtitle: '4 active notices',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const ImportantAnnouncementsPage(),
          ),
        ),
      ),
      _ServiceTileData(
        icon: Icons.calendar_today_outlined,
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
        icon: Icons.account_balance_wallet_outlined,
        title: 'Govt schemes',
        subtitle: 'Welfare benefits',
        onTap: () =>
            AppNavigation.switchTab(context, AppNavigation.schemesTab),
      ),
      _ServiceTileData(
        icon: Icons.school_outlined,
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
        icon: Icons.mic_none_rounded,
        title: 'Voice complaint',
        subtitle: 'Speak in EN/HI/MR',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const ComplaintRegisterPage(),
          ),
        ),
      ),
      _ServiceTileData(
        icon: Icons.support_agent_outlined,
        title: 'Contact MLA',
        subtitle: 'Office & petitions',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const ContactMlaOfficePage(),
          ),
        ),
      ),
      _ServiceTileData(
        icon: Icons.groups_outlined,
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
        icon: Icons.calendar_month_outlined,
        title: 'Event calendar',
        subtitle: 'Dates & time slots',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const EventDateTimePage(),
          ),
        ),
      ),
      _ServiceTileData(
        icon: Icons.thunderstorm_outlined,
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

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: tiles.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.24,
      ),
      itemBuilder: (context, index) => _buildServiceTile(tiles[index]),
    );
  }

  Widget _buildServiceTile(_ServiceTileData item) {
    final bgColor = item.isEmergency ? _sosBg : _cardBg;
    final borderColor = item.isEmergency ? _sosBorder : _borderColor;
    final iconBoxColor = item.isEmergency ? _sosRed : _iconTileBg;
    final iconColor = item.isEmergency ? Colors.white : _deepTeal;
    final titleColor = item.isEmergency ? _sosRed : _textPrimary;
    final subtitleColor = item.isEmergency ? _sosRed : _textSecondary;

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: iconBoxColor,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(item.icon, color: iconColor, size: 17),
              ),
              Column(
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
                      fontSize: 13,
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
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isEmergency = false,
  });

  final IconData icon;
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
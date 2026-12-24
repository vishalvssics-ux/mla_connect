import 'package:flutter/material.dart';
import 'package:mla_connect_/complaint%20details/complaint_details.dart';
import 'package:mla_connect_/event%20details/event_details.dart';
import 'package:mla_connect_/important%20message/important_message.dart';
import 'package:mla_connect_/navigation/main_shell.dart';
import 'package:mla_connect_/notification/notification_page.dart';
import 'package:mla_connect_/schemes&scholarship/schems_scholarship.dart';
import 'package:mla_connect_/voice%20complaint/voice_complaint.dart';



class NagarSevaHomeDashboard extends StatefulWidget {
  const NagarSevaHomeDashboard({super.key});

  @override
  State<NagarSevaHomeDashboard> createState() => _NagarSevaHomeDashboardState();
}

class _NagarSevaHomeDashboardState extends State<NagarSevaHomeDashboard> {
  static const Color _deepTeal = Color(0xFF064E78);
  static const Color _deepTealDark = Color(0xFF043D5E);
  static const Color _pageBg = Color(0xFFF6F7FA);
  static const Color _cardBg = Colors.white;
  static const Color _borderColor = Color(0xFFE4E8EF);
  static const Color _textPrimary = Color(0xFF1F2937);
  static const Color _textSecondary = Color(0xFF6B7280);
  static const Color _announcementBg = Color(0xFFE6E2FB);
  static const Color _announcementAccent = Color(0xFF2858A6);
  static const Color _inProgressBg = Color(0xFFE6E1FA);
  static const Color _inProgressText = Color(0xFF6953B8);
  static const Color _resolvedBg = Color(0xFFEAF0F6);
  static const Color _resolvedText = Color(0xFF475569);
  static const Color _iconTileBg = Color(0xFFF2F5FA);

  void _showMessage(BuildContext context, String text) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1E22),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: _pageBg,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.35),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHeroHeader(context),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildStatCardsRow(context),
                                const SizedBox(height: 14),
                                _buildFileComplaintButton(context),
                                const SizedBox(height: 20),
                                _buildSectionHeader(
                                  title: 'Important announcements',
                                  actionLabel: 'View all',
                                  onActionTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const ImportantAnnouncementsPage(),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                _buildAnnouncementCard(context),
                                const SizedBox(height: 20),
                                _buildSectionHeader(
                                  title: 'Recent complaints',
                                  actionLabel: 'See all',
                                  onActionTap: () => AppNavigation.switchTab(
                                    context,
                                    AppNavigation.complaintsTab,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                _buildComplaintCard(
                                  context: context,
                                  ticketId: '#GRV-4821',
                                  statusLabel: 'In Progress',
                                  statusBg: _inProgressBg,
                                  statusTextColor: _inProgressText,
                                  title: 'Streetlight outage near MG Road',
                                  subtitle:
                                      'Assigned to Ward Electrical Team \u2022 Updated 2h ago',
                                ),
                                const SizedBox(height: 10),
                                _buildComplaintCard(
                                  context: context,
                                  ticketId: '#GRV-4790',
                                  statusLabel: 'Resolved',
                                  statusBg: _resolvedBg,
                                  statusTextColor: _resolvedText,
                                  title: 'Storm drain cleaning \u2014 Gandhi Chowk',
                                  subtitle:
                                      'Closed by Sanitation Dept \u2022 Dec 06',
                                ),
                                const SizedBox(height: 20),
                                _buildSectionHeader(
                                  title: 'Events & citizen schemes',
                                  actionLabel: 'Explore',
                                  onActionTap: () => AppNavigation.switchTab(
                                    context,
                                    AppNavigation.schemesTab,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                _buildSchemeOrEventTile(
                                  context: context,
                                  icon: Icons.calendar_today_outlined,
                                  title: 'Ward 12 Jan Sunwai',
                                  subtitle:
                                      'Dec 14, 10:30 AM \u2022 Civic Hall',
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const EventDetailsPage(),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                _buildSchemeOrEventTile(
                                  context: context,
                                  icon: Icons.workspace_premium_outlined,
                                  title: 'Youth Merit Scholarship',
                                  subtitle:
                                      'Applications open until Dec 31',
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const SchemeScholarshipDetailPage(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const AppBottomNavBar(selectedIndex: AppNavigation.homeTab),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroHeader(BuildContext context) {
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
                        fontSize: 11.5,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              _HeaderCircleButton(
                icon: Icons.accessibility_new_rounded,
                onTap: () =>
                    _showMessage(context, 'Accessibility options opened'),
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
            'Good evening, Ananya',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Track ward complaints, civic notices, and local welfare schemes.',
            style: TextStyle(
              color: Color(0xFFCDE1EE),
              fontSize: 12.5,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCardsRow(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            label: 'Active complaints',
            count: '02',
            footnote: '1 in progress',
            icon: Icons.assignment_late_outlined,
            onTap: () => AppNavigation.switchTab(
              context,
              AppNavigation.complaintsTab,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            label: 'Open schemes',
            count: '06',
            footnote: '2 scholarships',
            icon: Icons.school_outlined,
            onTap: () => AppNavigation.switchTab(
              context,
              AppNavigation.schemesTab,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String label,
    required String count,
    required String footnote,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: _cardBg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        color: _textSecondary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Icon(icon, size: 16, color: _deepTeal),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                count,
                style: const TextStyle(
                  color: _textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.w500,
                  height: 1.1,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                footnote,
                style: const TextStyle(
                  color: _textSecondary,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFileComplaintButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: ElevatedButton.icon(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const ComplaintRegisterPage(),
          ),
        ),
        icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
        label: const Text(
          'File a new complaint',
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: _deepTeal,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required String actionLabel,
    required VoidCallback onActionTap,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: _textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: onActionTap,
          child: Text(
            actionLabel,
            style: const TextStyle(
              color: _deepTeal,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAnnouncementCard(BuildContext context) {
    return Material(
      color: _announcementBg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const ImportantAnnouncementsPage(),
          ),
        ),
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(
                  Icons.campaign_outlined,
                  color: _announcementAccent,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Water supply maintenance \u2014 Ward 12',
                      style: TextStyle(
                        color: _textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Pipeline pressure testing scheduled Thursday, 6:00 AM \u2013 10:00 AM. Store water in advance.',
                      style: TextStyle(
                        color: Color(0xFF4B5563),
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildComplaintCard({
    required BuildContext context,
    required String ticketId,
    required String statusLabel,
    required Color statusBg,
    required Color statusTextColor,
    required String title,
    required String subtitle,
  }) {
    return Material(
      color: _cardBg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const ComplaintDetailsPage(),
          ),
        ),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    ticketId,
                    style: const TextStyle(
                      color: _textSecondary,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      statusLabel,
                      style: TextStyle(
                        color: statusTextColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                title,
                style: const TextStyle(
                  color: _textPrimary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  color: _textSecondary,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSchemeOrEventTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return Material(
      color: _cardBg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap ?? () => _showMessage(context, 'Selected $title'),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _borderColor),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: _iconTileBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: _deepTeal, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: _textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: _textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF9CA3AF),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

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
import 'package:flutter/material.dart';
import 'package:mla_connect_/complaint%20details/complaint_details.dart';
import 'package:mla_connect_/event%20details/event_details.dart';
import 'package:mla_connect_/important%20message/important_message.dart';
import 'package:mla_connect_/navigation/main_shell.dart';
import 'package:mla_connect_/notification/notification_page.dart';
import 'package:mla_connect_/providers/auth_provider.dart';
import 'package:mla_connect_/providers/dashboard_provider.dart';
import 'package:mla_connect_/schemes&scholarship/schems_scholarship.dart';
import 'package:mla_connect_/voice%20complaint/voice_complaint.dart';
import 'package:provider/provider.dart';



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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardProvider>().loadDashboard();
    });
  }

  Future<void> _loadDashboard() =>
      context.read<DashboardProvider>().loadDashboard();

  String get _firstName => context.watch<AuthProvider>().firstName;

  String get _wardLabel {
    final ward = context.watch<AuthProvider>().ward;
    return ward.isNotEmpty ? ward : 'Select Ward';
  }

  void _showMessage(BuildContext context, String text) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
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
                                Builder(
                                  builder: (context) {
                                    final dashboard =
                                        context.watch<DashboardProvider>();
                                    if (dashboard.isLoading &&
                                        dashboard.recentComplaints.isEmpty) {
                                      return const Padding(
                                        padding:
                                            EdgeInsets.symmetric(vertical: 16),
                                        child: Center(
                                          child: CircularProgressIndicator(),
                                        ),
                                      );
                                    }
                                    if (dashboard.recentComplaints.isEmpty) {
                                      return Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(14),
                                        decoration: BoxDecoration(
                                          color: _cardBg,
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          border:
                                              Border.all(color: _borderColor),
                                        ),
                                        child: Text(
                                          dashboard.error ??
                                              'No recent complaints found.',
                                          style: const TextStyle(
                                            color: _textSecondary,
                                            fontSize: 14,
                                          ),
                                        ),
                                      );
                                    }
                                    final items = dashboard.recentComplaints
                                        .take(2)
                                        .toList();
                                    return Column(
                                      children:
                                          List.generate(items.length, (i) {
                                        final c = items[i];
                                        final status =
                                            (c['status'] ?? 'Open').toString();
                                        final isInProg =
                                            status == 'In Progress';
                                        final officer = c['assignedOfficer']
                                            as Map<String, dynamic>?;
                                        final dept = (officer?['department'] ??
                                                'Ward Office')
                                            .toString();
                                        return Padding(
                                          padding: EdgeInsets.only(
                                            bottom:
                                                i == items.length - 1 ? 0 : 10,
                                          ),
                                          child: _buildComplaintCard(
                                            context: context,
                                            complaintId:
                                                (c['_id'] ?? '').toString(),
                                            ticketId:
                                                (c['ticketId'] ?? '#GRV-0000')
                                                    .toString(),
                                            statusLabel: status,
                                            statusBg: isInProg
                                                ? _inProgressBg
                                                : _resolvedBg,
                                            statusTextColor: isInProg
                                                ? _inProgressText
                                                : _resolvedText,
                                            title:
                                                (c['title'] ?? '').toString(),
                                            subtitle:
                                                '$dept \u2022 ${c['location'] ?? ''}',
                                          ),
                                        );
                                      }),
                                    );
                                  },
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
                                Builder(
                                  builder: (context) {
                                    final dashboard =
                                        context.watch<DashboardProvider>();
                                    final topEvent = dashboard.topEvent;
                                    final topScholarship =
                                        dashboard.topScholarship;
                                    return Column(
                                      children: [
                                        if (topEvent != null) ...[
                                          _buildSchemeOrEventTile(
                                            context: context,
                                            icon: Icons.calendar_today_outlined,
                                            title: (topEvent['title'] ?? '')
                                                .toString(),
                                            subtitle:
                                                '${topEvent['startTime'] ?? ''} \u2022 ${topEvent['venue'] ?? ''}',
                                            onTap: () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    EventDetailsPage(
                                                  eventId: topEvent['_id']
                                                      ?.toString(),
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 10),
                                        ],
                                        if (topScholarship != null)
                                          _buildSchemeOrEventTile(
                                            context: context,
                                            icon: Icons
                                                .workspace_premium_outlined,
                                            title:
                                                (topScholarship['title'] ?? '')
                                                    .toString(),
                                            subtitle:
                                                (topScholarship['deadline'] ??
                                                        '')
                                                    .toString(),
                                            onTap: () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    SchemeScholarshipDetailPage(
                                                  schemeId:
                                                      topScholarship['_id']
                                                          ?.toString(),
                                                ),
                                              ),
                                            ),
                                          ),
                                        if (topEvent == null &&
                                            topScholarship == null)
                                          Container(
                                            width: double.infinity,
                                            padding: const EdgeInsets.all(14),
                                            decoration: BoxDecoration(
                                              color: _cardBg,
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                              border: Border.all(
                                                  color: _borderColor),
                                            ),
                                            child: const Text(
                                              'No upcoming events or featured schemes right now.',
                                              style: TextStyle(
                                                color: _textSecondary,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ),
                                      ],
                                    );
                                  },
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'NagarSeva',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _wardLabel,
                      style: const TextStyle(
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
                onTap: () =>
                    _showMessage(context, 'Accessibility options opened'),
              ),
              const SizedBox(width: 8),
              _HeaderCircleButton(
                icon: Icons.notifications_none_rounded,
                showDot:
                    context.watch<DashboardProvider>().unreadNotifications > 0,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const NotificationsPage(),
                  ),
                ).then((_) => _loadDashboard()),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Good evening, $_firstName',
            style: const TextStyle(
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
              fontSize: 13.5,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCardsRow(BuildContext context) {
    final dashboard = context.watch<DashboardProvider>();
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            label: 'Active complaints',
            count: dashboard.activeComplaints.toString().padLeft(2, '0'),
            footnote: '${dashboard.inProgressComplaints} in progress',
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
            count: dashboard.openSchemes.toString().padLeft(2, '0'),
            footnote: '${dashboard.openScholarships} scholarships',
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
                        fontSize: 13,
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
                  fontSize: 13,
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
        ).then((_) => _loadDashboard()),
        icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
        label: const Text(
          'File a new complaint',
          style: TextStyle(
            fontSize: 14.5,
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
              fontSize: 13.5,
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (context.watch<DashboardProvider>().topAnnouncement?['title'] ??
                              'No active announcements')
                          .toString(),
                      style: const TextStyle(
                        color: _textPrimary,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      (context.watch<DashboardProvider>().topAnnouncement?['description'] ??
                              'All ward civic notices will appear here once published.')
                          .toString(),
                      style: const TextStyle(
                        color: Color(0xFF4B5563),
                        fontSize: 14,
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
    String? complaintId,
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
            builder: (_) => ComplaintDetailsPage(complaintId: complaintId),
          ),
        ).then((_) => _loadDashboard()),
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
                      fontSize: 13,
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
                        fontSize: 13,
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
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  color: _textSecondary,
                  fontSize: 13,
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
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: _textSecondary,
                        fontSize: 13,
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
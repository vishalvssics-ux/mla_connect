import 'package:flutter/material.dart';
import 'package:mla_connect_/complaint%20details/complaint_details.dart';
import 'package:mla_connect_/emergency%20contact/emergency_contact.dart';
import 'package:mla_connect_/event%20details/event_details.dart';
import 'package:mla_connect_/important%20message/important_message.dart';
import 'package:mla_connect_/mla%20contact/mla_contact.dart';
import 'package:mla_connect_/mla%20programmes/mla_programmes.dart';
import 'package:mla_connect_/navigation/main_shell.dart';
import 'package:mla_connect_/notification/notification_page.dart';
import 'package:mla_connect_/providers/auth_provider.dart';
import 'package:mla_connect_/providers/dashboard_provider.dart';
import 'package:mla_connect_/providers/mla_provider.dart';
import 'package:mla_connect_/schemes&scholarship/schems_scholarship.dart';
import 'package:mla_connect_/voice%20complaint/voice_complaint.dart';
import 'package:provider/provider.dart';

class NagarSevaHomeDashboard extends StatefulWidget {
  const NagarSevaHomeDashboard({super.key});

  @override
  State<NagarSevaHomeDashboard> createState() => _NagarSevaHomeDashboardState();
}

class _NagarSevaHomeDashboardState extends State<NagarSevaHomeDashboard> {
  static const Color _primaryBlue = Color(0xFF0A4DA2);
  static const Color _deepNavy = Color(0xFF064E78);
  static const Color _accentGreen = Color(0xFF15803D);
  static const Color _pageBg = Color(0xFFF6F8FC);
  static const Color _cardBg = Colors.white;
  static const Color _borderColor = Color(0xFFE4E8EF);
  static const Color _textPrimary = Color(0xFF111827);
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
      _refreshAll();
    });
  }

  Future<void> _refreshAll() async {
    await Future.wait([
      context.read<DashboardProvider>().loadDashboard(),
      context.read<MlaProvider>().fetchMlaOffice(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final dashboard = context.watch<DashboardProvider>();
    final mlaProvider = context.watch<MlaProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: _pageBg,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context, dashboard.unreadNotifications),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refreshAll,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeroBanner(
                        context: context,
                        mlaOffice: mlaProvider.mlaOffice,
                        userName: auth.firstName,
                        ward: auth.ward,
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Quick Actions',
                        style: TextStyle(
                          color: _textPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildQuickActionsRow(context),
                      const SizedBox(height: 18),
                      _buildStatsRow(context, dashboard),
                      const SizedBox(height: 20),
                      _buildSectionHeader(
                        title: 'Important announcements',
                        actionLabel: 'View all',
                        onActionTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ImportantAnnouncementsPage(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildAnnouncementCard(context, dashboard),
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
                      _buildRecentComplaintsSection(context, dashboard),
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
                      _buildEventsAndSchemesSection(context, dashboard),
                    ],
                  ),
                ),
              ),
            ),
            const AppBottomNavBar(selectedIndex: AppNavigation.homeTab),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, int unreadCount) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFC8DCF4)),
            ),
            child: Image.asset(
              'assets/images/mla_connect_logo.png',
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              text: const TextSpan(
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
                children: [
                  TextSpan(
                    text: 'MLA ',
                    style: TextStyle(color: _primaryBlue),
                  ),
                  TextSpan(
                    text: 'Connect',
                    style: TextStyle(color: _accentGreen),
                  ),
                ],
              ),
            ),
          ),
          InkWell(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const NotificationsPage(),
              ),
            ).then((_) {
              if (mounted) _refreshAll();
            }),
            borderRadius: BorderRadius.circular(999),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F6FA),
                    shape: BoxShape.circle,
                    border: Border.all(color: _borderColor),
                  ),
                  child: const Icon(
                    Icons.notifications_none_rounded,
                    color: _textPrimary,
                    size: 21,
                  ),
                ),
                if (unreadCount > 0)
                  Positioned(
                    right: 2,
                    top: 2,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: const BoxDecoration(
                        color: Color(0xFFEF4444),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroBanner({
    required BuildContext context,
    required Map<String, dynamic>? mlaOffice,
    required String userName,
    required String ward,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF0F6FF),
            Color(0xFFDCEBFF),
          ],
        ),
        border: Border.all(color: const Color(0xFFD4E4F7)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0A4DA2).withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 14, 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: const BoxDecoration(
                          color: _primaryBlue,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.volunteer_activism_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Welcome, $userName!\nThank you for your support and trust.',
                        style: const TextStyle(
                          color: _textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Thank You For Being A Part Of Us!',
                        style: TextStyle(
                          color: _accentGreen,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 96,
                  height: 112,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFC5DAF5),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          'assets/images/mla_connect_logo.png',
                          width: 64,
                          height: 64,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'MLA Office',
                        style: TextStyle(
                          color: _primaryBlue,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsRow(BuildContext context) {
    final actions = [
      (
        label: 'Raise\nComplaint',
        icon: Icons.feedback_rounded,
        iconColor: const Color(0xFFD97706),
        bgColor: const Color(0xFFFEF3C7),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ComplaintRegisterPage()),
        ).then((_) {
          if (mounted) _refreshAll();
        }),
      ),
      (
        label: 'Become a\nVolunteer',
        icon: Icons.groups_rounded,
        iconColor: const Color(0xFF15803D),
        bgColor: const Color(0xFFDCFCE7),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MlaProgrammesPage()),
        ),
      ),
      (
        label: 'Suggest\nan Idea',
        icon: Icons.lightbulb_rounded,
        iconColor: const Color(0xFF6D28D9),
        bgColor: const Color(0xFFEDE9FE),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ContactMlaOfficePage()),
        ),
      ),
      (
        label: 'Donate\nBlood',
        icon: Icons.water_drop_rounded,
        iconColor: const Color(0xFFDC2626),
        bgColor: const Color(0xFFFEE2E2),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const EmergencyContactsPage()),
        ),
      ),
    ];

    return Row(
      children: List.generate(actions.length, (i) {
        final item = actions[i];
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i == actions.length - 1 ? 0 : 8),
            child: Material(
              color: _cardBg,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                onTap: item.onTap,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _borderColor),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: item.bgColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          item.icon,
                          color: item.iconColor,
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _textPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          height: 1.25,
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

  Widget _buildStatsRow(BuildContext context, DashboardProvider dashboard) {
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
                  Icon(icon, size: 17, color: _deepNavy),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                count,
                style: const TextStyle(
                  color: _textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  height: 1.0,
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

  Widget _buildSectionHeader({
    required String title,
    required String actionLabel,
    required VoidCallback onActionTap,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: _textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        InkWell(
          onTap: onActionTap,
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Text(
              actionLabel,
              style: const TextStyle(
                color: _primaryBlue,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAnnouncementCard(
    BuildContext context,
    DashboardProvider dashboard,
  ) {
    final top = dashboard.topAnnouncement;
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
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (top?['title'] ?? 'No active announcements').toString(),
                      style: const TextStyle(
                        color: _textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      (top?['description'] ??
                              'All ward civic notices will appear here once published.')
                          .toString(),
                      style: const TextStyle(
                        color: Color(0xFF4B5563),
                        fontSize: 13,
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

  Widget _buildRecentComplaintsSection(
    BuildContext context,
    DashboardProvider dashboard,
  ) {
    if (dashboard.isLoading && dashboard.recentComplaints.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (dashboard.recentComplaints.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _borderColor),
        ),
        child: Text(
          dashboard.error ?? 'No recent complaints found.',
          style: const TextStyle(
            color: _textSecondary,
            fontSize: 13,
          ),
        ),
      );
    }

    final items = dashboard.recentComplaints.take(2).toList();
    return Column(
      children: List.generate(items.length, (i) {
        final c = items[i];
        final status = (c['status'] ?? 'Open').toString();
        final isInProg = status == 'In Progress';
        final officer = c['assignedOfficer'] as Map<String, dynamic>?;
        final dept = (officer?['department'] ?? 'Ward Office').toString();
        return Padding(
          padding: EdgeInsets.only(bottom: i == items.length - 1 ? 0 : 10),
          child: _buildComplaintCard(
            context: context,
            complaintId: (c['_id'] ?? '').toString(),
            ticketId: (c['ticketId'] ?? '#GRV-0000').toString(),
            statusLabel: status,
            statusBg: isInProg ? _inProgressBg : _resolvedBg,
            statusTextColor: isInProg ? _inProgressText : _resolvedText,
            title: (c['title'] ?? '').toString(),
            subtitle: '$dept \u2022 ${c['location'] ?? ''}',
          ),
        );
      }),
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
        ).then((_) {
          if (mounted) _refreshAll();
        }),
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
                      vertical: 3.5,
                    ),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      statusLabel,
                      style: TextStyle(
                        color: statusTextColor,
                        fontSize: 12,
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
                  fontSize: 14,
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

  Widget _buildEventsAndSchemesSection(
    BuildContext context,
    DashboardProvider dashboard,
  ) {
    final topEvent = dashboard.topEvent;
    final topScholarship = dashboard.topScholarship;

    if (topEvent == null && topScholarship == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _borderColor),
        ),
        child: const Text(
          'No upcoming events or featured schemes right now.',
          style: TextStyle(
            color: _textSecondary,
            fontSize: 13,
          ),
        ),
      );
    }

    return Column(
      children: [
        if (topEvent != null) ...[
          _buildSchemeOrEventTile(
            context: context,
            icon: Icons.calendar_today_outlined,
            title: (topEvent['title'] ?? '').toString(),
            subtitle:
                '${topEvent['startTime'] ?? ''} \u2022 ${topEvent['venue'] ?? ''}',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => EventDetailsPage(
                  eventId: topEvent['_id']?.toString(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        if (topScholarship != null)
          _buildSchemeOrEventTile(
            context: context,
            icon: Icons.workspace_premium_outlined,
            title: (topScholarship['title'] ?? '').toString(),
            subtitle: (topScholarship['deadline'] ?? '').toString(),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SchemeScholarshipDetailPage(
                  schemeId: topScholarship['_id']?.toString(),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSchemeOrEventTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: _cardBg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _borderColor),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: _iconTileBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: _deepNavy),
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

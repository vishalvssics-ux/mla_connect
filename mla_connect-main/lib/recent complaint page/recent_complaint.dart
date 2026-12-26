import 'package:flutter/material.dart';
import 'package:mla_connect_/complaint%20details/complaint_details.dart';
import 'package:mla_connect_/navigation/main_shell.dart';
import 'package:mla_connect_/notification/notification_page.dart';
import 'package:mla_connect_/services/api_service.dart';
import 'package:mla_connect_/voice%20complaint/voice_complaint.dart';



enum ComplaintStatusFilter {
  all('All'),
  open('Open'),
  inProgress('In Progress'),
  resolved('Resolved');

  const ComplaintStatusFilter(this.label);
  final String label;
}

class GrievanceItem {
  const GrievanceItem({
    this.id,
    required this.ticketId,
    required this.title,
    required this.description,
    required this.metaText,
    required this.status,
  });

  final String? id;
  final String ticketId;
  final String title;
  final String description;
  final String metaText;
  final ComplaintStatusFilter status;
}

class RecentComplaintsPage extends StatefulWidget {
  const RecentComplaintsPage({super.key});

  @override
  State<RecentComplaintsPage> createState() => _RecentComplaintsPageState();
}

class _RecentComplaintsPageState extends State<RecentComplaintsPage> {
  static const Color _deepTeal = Color(0xFF064E78);
  static const Color _deepTealDark = Color(0xFF043D5E);
  static const Color _pageBg = Color(0xFFF6F7FA);
  static const Color _cardBg = Colors.white;
  static const Color _borderColor = Color(0xFFE4E8EF);
  static const Color _textPrimary = Color(0xFF1F2937);
  static const Color _textSecondary = Color(0xFF6B7280);

  static const Color _inProgressBg = Color(0xFFE6E1FA);
  static const Color _inProgressText = Color(0xFF6953B8);
  static const Color _openBg = Color(0xFF8B4F00);
  static const Color _openText = Colors.white;
  static const Color _resolvedBg = Color(0xFFEAF0F6);
  static const Color _resolvedText = Color(0xFF475569);

  final TextEditingController _searchController = TextEditingController();
  ComplaintStatusFilter _selectedFilter = ComplaintStatusFilter.all;
  String _searchQuery = '';

  List<GrievanceItem> _complaints = [
    const GrievanceItem(
      ticketId: '#GRV-4821',
      title: 'Streetlight outage near MG Road',
      description:
          'Three LED poles unlit opposite Central Market gate since Monday evening.',
      metaText: 'Ward Electrical Team \u2022 2h ago',
      status: ComplaintStatusFilter.inProgress,
    ),
    const GrievanceItem(
      ticketId: '#GRV-4815',
      title: 'Pothole repair near Shivaji Park',
      description:
          'Deep waterlogged pothole at the school crossing causing slow traffic.',
      metaText: 'Awaiting inspection \u2022 Dec 08',
      status: ComplaintStatusFilter.open,
    ),
    const GrievanceItem(
      ticketId: '#GRV-4790',
      title: 'Storm drain cleaning \u2014 Gandhi Chowk',
      description:
          'Silt cleared and drain cover replaced along the east footpath.',
      metaText: 'Sanitation Dept \u2022 Dec 06',
      status: ComplaintStatusFilter.resolved,
    ),
    const GrievanceItem(
      ticketId: '#GRV-4762',
      title: 'Irregular waste collection \u2014 Lane 4',
      description:
          'Morning collection van route restored to 7:30 AM daily schedule.',
      metaText: 'Solid Waste Mgmt \u2022 Dec 02',
      status: ComplaintStatusFilter.resolved,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadComplaints();
  }

  ComplaintStatusFilter _mapStatus(String status) {
    switch (status) {
      case 'In Progress':
        return ComplaintStatusFilter.inProgress;
      case 'Resolved':
        return ComplaintStatusFilter.resolved;
      default:
        return ComplaintStatusFilter.open;
    }
  }

  Future<void> _loadComplaints() async {
    try {
      final res = await ApiService.getComplaints();
      final list = (res['complaints'] as List<dynamic>?) ?? [];
      if (!mounted || list.isEmpty) return;
      setState(() {
        _complaints = list.map((raw) {
          final c = raw as Map<String, dynamic>;
          final officer = c['assignedOfficer'] as Map<String, dynamic>?;
          final dept = (officer?['department'] ?? 'Ward Office').toString();
          final loc = (c['location'] ?? '').toString();
          return GrievanceItem(
            id: c['_id']?.toString(),
            ticketId: (c['ticketId'] ?? '#GRV-0000').toString(),
            title: (c['title'] ?? '').toString(),
            description: (c['description'] ?? '').toString(),
            metaText: loc.isNotEmpty ? '$dept \u2022 $loc' : dept,
            status: _mapStatus((c['status'] ?? 'Open').toString()),
          );
        }).toList();
      });
    } catch (_) {
      // Keep fallback items if offline
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<GrievanceItem> get _filteredComplaints {
    return _complaints.where((item) {
      final matchesStatus =
          _selectedFilter == ComplaintStatusFilter.all ||
              item.status == _selectedFilter;
      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          item.ticketId.toLowerCase().contains(q) ||
          item.title.toLowerCase().contains(q) ||
          item.description.toLowerCase().contains(q) ||
          item.metaText.toLowerCase().contains(q);
      return matchesStatus && matchesQuery;
    }).toList();
  }

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleComplaints = _filteredComplaints;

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
                          _buildHeader(context),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildSearchField(),
                                const SizedBox(height: 12),
                                _buildFilterChips(),
                                const SizedBox(height: 14),
                                _buildFileComplaintButton(context),
                                const SizedBox(height: 16),
                                if (visibleComplaints.isEmpty)
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(24),
                                    decoration: BoxDecoration(
                                      color: _cardBg,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(color: _borderColor),
                                    ),
                                    child: const Text(
                                      'No matching complaints found.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: _textSecondary,
                                        fontSize: 13,
                                      ),
                                    ),
                                  )
                                else
                                  ...List.generate(visibleComplaints.length, (
                                    index,
                                  ) {
                                    final item = visibleComplaints[index];
                                    return Padding(
                                      padding: EdgeInsets.only(
                                        bottom: index ==
                                                visibleComplaints.length - 1
                                            ? 0
                                            : 12,
                                      ),
                                      child: _buildComplaintCard(context, item),
                                    );
                                  }),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const AppBottomNavBar(selectedIndex: AppNavigation.complaintsTab),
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
                        fontSize: 11.5,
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
            'Recent complaints',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22.5,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Track grievance progress, officer assignments, and resolution notes.',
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

  Widget _buildSearchField() {
    return Container(
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _borderColor),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _searchQuery = value),
        style: const TextStyle(color: _textPrimary, fontSize: 13),
        decoration: InputDecoration(
          hintText: 'Search by #GRV ID or location',
          hintStyle: const TextStyle(color: _textSecondary, fontSize: 12.5),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: _textSecondary,
            size: 19,
          ),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    color: _textSecondary,
                    size: 18,
                  ),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: ComplaintStatusFilter.values.map((filter) {
          final isSelected = _selectedFilter == filter;
          final label = filter == ComplaintStatusFilter.all
              ? 'All (${_complaints.length})'
              : filter.label;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () => setState(() => _selectedFilter = filter),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7.5,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? _deepTeal : Colors.white,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: isSelected ? _deepTeal : const Color(0xFFDCE2EC),
                  ),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : const Color(0xFF4B5563),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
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
        ).then((_) => _loadComplaints()),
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

  Widget _buildComplaintCard(BuildContext context, GrievanceItem item) {
    final (badgeBg, badgeTextColor) = _badgeStyleFor(item.status);

    return Material(
      color: _cardBg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ComplaintDetailsPage(complaintId: item.id),
          ),
        ).then((_) => _loadComplaints()),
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
                    item.ticketId,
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
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      item.status.label,
                      style: TextStyle(
                        color: badgeTextColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                item.title,
                style: const TextStyle(
                  color: _textPrimary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.description,
                style: const TextStyle(
                  color: Color(0xFF4B5563),
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      item.metaText,
                      style: const TextStyle(
                        color: _textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: _deepTeal,
                    size: 18,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  (Color, Color) _badgeStyleFor(ComplaintStatusFilter status) {
    switch (status) {
      case ComplaintStatusFilter.open:
        return (_openBg, _openText);
      case ComplaintStatusFilter.inProgress:
        return (_inProgressBg, _inProgressText);
      case ComplaintStatusFilter.resolved:
        return (_resolvedBg, _resolvedText);
      case ComplaintStatusFilter.all:
        return (_resolvedBg, _resolvedText);
    }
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
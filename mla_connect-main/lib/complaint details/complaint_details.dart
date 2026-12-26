import 'package:flutter/material.dart';
import 'package:mla_connect_/navigation/main_shell.dart';
import 'package:mla_connect_/services/api_client.dart';
import 'package:mla_connect_/services/api_service.dart';



enum TimelineStepState {
  completed,
  active,
  pending,
}

class RedressalStep {
  const RedressalStep({
    required this.title,
    required this.subtitle,
    required this.state,
  });

  final String title;
  final String subtitle;
  final TimelineStepState state;
}

class ComplaintDetailsPage extends StatefulWidget {
  const ComplaintDetailsPage({super.key, this.complaintId});

  final String? complaintId;

  @override
  State<ComplaintDetailsPage> createState() => _ComplaintDetailsPageState();
}

class _ComplaintDetailsPageState extends State<ComplaintDetailsPage> {
  static const Color _deepTeal = Color(0xFF064E78);
  static const Color _deepTealDark = Color(0xFF043D5E);
  static const Color _pageBg = Color(0xFFF6F7FA);
  static const Color _cardBg = Colors.white;
  static const Color _borderColor = Color(0xFFE4E8EF);
  static const Color _textPrimary = Color(0xFF1F2937);
  static const Color _textSecondary = Color(0xFF6B7280);
  static const Color _statusBadgeBg = Color(0xFFE6E1FA);
  static const Color _statusBadgeText = Color(0xFF6953B8);
  static const Color _attachmentBg = Color(0xFFF3F5FA);

  String? _loadedId;
  String _ticketId = '#GRV-4821';
  String _title = 'Streetlight outage near MG Road';
  String _category = 'Street Lighting & Power';
  String _status = 'In Progress';
  String _location = 'MG Road, opposite Central Market Gate, Ward 12';
  String _assignedOfficer = 'Rajesh Kulkarni \u2022 Junior Engineer (Electrical)';
  String _description =
      'Three LED streetlight poles have been unlit since Monday evening, creating low visibility near the pedestrian crossing outside Central Market.';
  String _attachmentName = 'mg-road-pole-01.jpg';
  bool _escalated = false;

  List<RedressalStep> _steps = [
    const RedressalStep(
      title: 'Complaint registered',
      subtitle: 'Dec 07, 6:45 PM \u2022 Ticket #GRV-4821 issued',
      state: TimelineStepState.completed,
    ),
    const RedressalStep(
      title: 'Assigned to Ward Electrical Team',
      subtitle: 'Dec 08, 9:15 AM \u2022 Routed to Rajesh Kulkarni',
      state: TimelineStepState.completed,
    ),
    const RedressalStep(
      title: 'Field inspection & relay check',
      subtitle:
          'Dec 09, 2:30 PM \u2022 Faulty feeder relay identified; replacement scheduled tonight.',
      state: TimelineStepState.active,
    ),
    const RedressalStep(
      title: 'Resolution & citizen confirmation',
      subtitle: 'Pending',
      state: TimelineStepState.pending,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadComplaint();
  }

  TimelineStepState _mapStepState(String? state) {
    switch (state) {
      case 'completed':
        return TimelineStepState.completed;
      case 'active':
        return TimelineStepState.active;
      default:
        return TimelineStepState.pending;
    }
  }

  void _applyComplaint(Map<String, dynamic> c) {
    _loadedId = c['_id']?.toString();
    _ticketId = (c['ticketId'] ?? _ticketId).toString();
    _title = (c['title'] ?? _title).toString();
    _category = (c['category'] ?? _category).toString();
    _status = (c['status'] ?? _status).toString();
    _location = (c['location'] ?? _location).toString();
    _description = (c['description'] ?? _description).toString();
    _escalated = c['escalated'] == true;

    final officer = c['assignedOfficer'] as Map<String, dynamic>?;
    if (officer != null) {
      final name = (officer['name'] ?? '').toString();
      final desig = (officer['designation'] ?? '').toString();
      _assignedOfficer = desig.isNotEmpty ? '$name \u2022 $desig' : name;
    }

    final photos = (c['photos'] as List<dynamic>?) ?? [];
    if (photos.isNotEmpty) {
      final first = photos.first as Map<String, dynamic>;
      _attachmentName = (first['filename'] ?? _attachmentName).toString();
    }

    final timeline = (c['timeline'] as List<dynamic>?) ?? [];
    if (timeline.isNotEmpty) {
      _steps = timeline.map((raw) {
        final s = raw as Map<String, dynamic>;
        return RedressalStep(
          title: (s['title'] ?? '').toString(),
          subtitle: (s['subtitle'] ?? '').toString(),
          state: _mapStepState(s['state']?.toString()),
        );
      }).toList();
    }
  }

  Future<void> _loadComplaint() async {
    try {
      Map<String, dynamic>? complaint;
      if (widget.complaintId != null && widget.complaintId!.isNotEmpty) {
        final res = await ApiService.getComplaintById(widget.complaintId!);
        complaint = res['complaint'] as Map<String, dynamic>?;
      } else {
        final res = await ApiService.getComplaints();
        final list = (res['complaints'] as List<dynamic>?) ?? [];
        if (list.isNotEmpty) complaint = list.first as Map<String, dynamic>;
      }
      if (!mounted || complaint == null) return;
      setState(() => _applyComplaint(complaint!));
    } catch (_) {
      // Keep fallback data if offline
    }
  }

  void _openFollowUpSheet(BuildContext context) {
    final noteController = TextEditingController();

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
                'Add follow-up note',
                style: TextStyle(
                  color: _textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Share additional details for #GRV-4821 with the Ward Electrical Team.',
                style: TextStyle(
                  color: _textSecondary,
                  fontSize: 12.5,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Enter update or landmark note...',
                  hintStyle: const TextStyle(color: _textSecondary, fontSize: 13),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: _borderColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: _borderColor),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () async {
                    final text = noteController.text.trim();
                    Navigator.pop(sheetContext);
                    if (text.isEmpty) return;
                    if (_loadedId != null) {
                      try {
                        final res = await ApiService.addComplaintFollowUp(
                          _loadedId!,
                          text,
                        );
                        if (!mounted) return;
                        if (res['complaint'] is Map<String, dynamic>) {
                          setState(() => _applyComplaint(
                              res['complaint'] as Map<String, dynamic>));
                        }
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Follow-up note submitted'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        return;
                      } on ApiException catch (e) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(e.message),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        return;
                      }
                    }
                    setState(() {
                      _steps.add(
                        RedressalStep(
                          title: 'Citizen follow-up note added',
                          subtitle: 'Just now \u2022 "$text"',
                          state: TimelineStepState.completed,
                        ),
                      );
                    });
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
                    'Submit note',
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

  Future<void> _handleEscalate(BuildContext context) async {
    if (_loadedId != null) {
      try {
        final res = await ApiService.escalateComplaint(_loadedId!);
        if (!mounted) return;
        if (res['complaint'] is Map<String, dynamic>) {
          setState(
              () => _applyComplaint(res['complaint'] as Map<String, dynamic>));
        } else {
          setState(() => _escalated = true);
        }
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              (res['message'] as String?) ??
                  'Ticket $_ticketId escalated to Ward Officer',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      } on ApiException catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), behavior: SnackBarBehavior.floating),
        );
        return;
      }
    }
    setState(() => _escalated = true);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Ticket $_ticketId escalated to Ward Officer'),
        behavior: SnackBarBehavior.floating,
      ),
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
                          _buildHeader(context),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                            child: Column(
                              children: [
                                _buildLocationAndOfficerCard(),
                                const SizedBox(height: 14),
                                _buildReportedIssueCard(context),
                                const SizedBox(height: 14),
                                _buildRedressalTimelineCard(),
                                const SizedBox(height: 16),
                                _buildPrimaryActionButton(context),
                                const SizedBox(height: 10),
                                _buildSecondaryActionButton(context),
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _ticketId,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Ward 12 \u2022 Grievance Ticket',
                      style: TextStyle(
                        color: Color(0xFFC7DFEE),
                        fontSize: 11.5,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _statusBadgeBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  _status,
                  style: const TextStyle(
                    color: _statusBadgeText,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            _title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w500,
              height: 1.22,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Category \u2022 $_category',
            style: const TextStyle(
              color: Color(0xFFCDE1EE),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationAndOfficerCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.location_on_outlined,
                  color: _deepTeal,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Location',
                      style: TextStyle(
                        color: _textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _location,
                      style: const TextStyle(
                        color: _textPrimary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: _borderColor),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.person_add_alt_1_outlined,
                  color: _deepTeal,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Assigned officer',
                      style: TextStyle(
                        color: _textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _assignedOfficer,
                      style: const TextStyle(
                        color: _textPrimary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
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

  Widget _buildReportedIssueCard(BuildContext context) {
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
          const Text(
            'Reported issue',
            style: TextStyle(
              color: _textPrimary,
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _description,
            style: const TextStyle(
              color: Color(0xFF4B5563),
              fontSize: 12.5,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: () {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Opening attachment: $_attachmentName'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: _attachmentBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE1E6F0)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.photo_camera_outlined,
                    size: 16,
                    color: _textPrimary,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      _attachmentName,
                      style: const TextStyle(
                        color: _textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const Text(
                    'Attached',
                    style: TextStyle(
                      color: _deepTeal,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRedressalTimelineCard() {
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
          const Text(
            'Redressal timeline',
            style: TextStyle(
              color: _textPrimary,
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          ...List.generate(_steps.length, (index) {
            final step = _steps[index];
            final isLast = index == _steps.length - 1;
            return _TimelineRow(
              step: step,
              showConnector: !isLast,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPrimaryActionButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: ElevatedButton.icon(
        onPressed: () => _openFollowUpSheet(context),
        icon: const Icon(Icons.chat_bubble_outline_rounded, size: 17),
        label: const Text(
          'Add follow-up note',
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

  Widget _buildSecondaryActionButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 44,
      child: OutlinedButton(
        onPressed: _escalated ? null : () => _handleEscalate(context),
        style: OutlinedButton.styleFrom(
          foregroundColor: _deepTeal,
          backgroundColor: Colors.white,
          side: const BorderSide(color: Color(0xFFDCE2EC)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        child: Text(
          _escalated ? 'Escalated to Ward Officer' : 'Escalate to Ward Officer',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.step,
    required this.showConnector,
  });

  final RedressalStep step;
  final bool showConnector;

  static const Color _deepTeal = Color(0xFF064E78);
  static const Color _textPrimary = Color(0xFF1F2937);
  static const Color _textSecondary = Color(0xFF6B7280);

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              _buildMarker(),
              if (showConnector)
                Expanded(
                  child: Container(
                    width: 1.5,
                    color: const Color(0xFFD5DCE6),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: showConnector ? 16 : 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: TextStyle(
                      color: step.state == TimelineStepState.active
                          ? _deepTeal
                          : _textPrimary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    step.subtitle,
                    style: const TextStyle(
                      color: _textSecondary,
                      fontSize: 11.5,
                      height: 1.38,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMarker() {
    switch (step.state) {
      case TimelineStepState.completed:
        return Container(
          width: 20,
          height: 20,
          decoration: const BoxDecoration(
            color: _deepTeal,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_rounded,
            color: Colors.white,
            size: 13,
          ),
        );
      case TimelineStepState.active:
        return Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: _deepTeal, width: 1.6),
          ),
          child: const Icon(
            Icons.more_horiz_rounded,
            color: _deepTeal,
            size: 13,
          ),
        );
      case TimelineStepState.pending:
        return Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF9CA3AF), width: 1.6),
          ),
        );
    }
  }
}
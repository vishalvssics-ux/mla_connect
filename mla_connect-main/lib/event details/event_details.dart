import 'package:flutter/material.dart';
import 'package:mla_connect_/navigation/main_shell.dart';
import 'package:mla_connect_/providers/event_provider.dart';
import 'package:provider/provider.dart';



class ScheduleSlot {
  const ScheduleSlot({
    required this.time,
    required this.period,
    required this.description,
  });

  final String time;
  final String period;
  final String description;
}

class EventDetailsPage extends StatefulWidget {
  const EventDetailsPage({super.key, this.eventId});

  final String? eventId;

  @override
  State<EventDetailsPage> createState() => _EventDetailsPageState();
}

class _EventDetailsPageState extends State<EventDetailsPage> {
  static const Color _deepTeal = Color(0xFF064E78);
  static const Color _deepTealDark = Color(0xFF043D5E);
  static const Color _pageBg = Color(0xFFF6F7FA);
  static const Color _cardBg = Colors.white;
  static const Color _borderColor = Color(0xFFE4E8EF);
  static const Color _textPrimary = Color(0xFF1F2937);
  static const Color _badgeLavender = Color(0xFFE2E0FA);
  static const Color _badgeTextPurple = Color(0xFF5D4EA8);

  String? _loadedId;
  String _badgeLabel = '';
  String _title = '';
  String _dateTimeLine = '';
  String _venue = '';
  String _chairedBy = '';
  String _entryNote = '';
  String _description = '';

  bool _isRsvpConfirmed = false;
  bool _addedToCalendar = false;

  List<ScheduleSlot> _scheduleSlots = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadEvent());
  }

  Future<void> _loadEvent() async {
    final provider = context.read<EventProvider>();
    Map<String, dynamic>? evt;
    if (widget.eventId != null && widget.eventId!.isNotEmpty) {
      await provider.fetchEventById(widget.eventId!);
      evt = provider.selectedEvent;
    } else {
      await provider.fetchEvents();
      if (provider.events.isNotEmpty) {
        evt = provider.events.first;
      }
    }
    if (!mounted || evt == null) return;
    final e = evt;
    setState(() {
      _loadedId = e['_id']?.toString();
      _badgeLabel = (e['badgeLabel'] ?? e['category'] ?? '').toString();
      _title = (e['title'] ?? '').toString();
      final start = (e['startTime'] ?? '').toString();
      final end = (e['endTime'] ?? '').toString();
      _dateTimeLine = end.isNotEmpty ? '$start \u2013 $end' : start;
      _venue = (e['venue'] ?? '').toString();
      _chairedBy = (e['chairedBy'] ?? '').toString();
      _entryNote = (e['entryNote'] ?? '').toString();
      _description = (e['description'] ?? '').toString();
      _isRsvpConfirmed = e['isRsvped'] == true;
      _addedToCalendar = e['isReminded'] == true;

      final slots = (e['timeSlots'] as List<dynamic>?) ?? [];
      _scheduleSlots = slots.map((raw) {
        final s = raw as Map<String, dynamic>;
        return ScheduleSlot(
          time: (s['time'] ?? s['range'] ?? '').toString(),
          period: (s['period'] ?? '').toString(),
          description: (s['activity'] ?? '').toString(),
        );
      }).toList();
    });
  }

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _toggleRsvp(BuildContext context) async {
    if (_loadedId == null) return;
    final provider = context.read<EventProvider>();
    final res = await provider.toggleRsvp(_loadedId!);
    if (!mounted) return;
    if (res != null) {
      setState(() => _isRsvpConfirmed = res['isRsvped'] == true);
      _showSnack(
        context,
        (res['message'] as String?) ??
            (_isRsvpConfirmed ? 'RSVP confirmed for $_title' : 'RSVP removed'),
      );
    } else {
      _showSnack(context, provider.error ?? 'Failed to update RSVP');
    }
  }

  Future<void> _handleAddToCalendar(BuildContext context) async {
    if (_loadedId == null) return;
    final provider = context.read<EventProvider>();
    final res = await provider.toggleReminder(_loadedId!);
    if (!mounted) return;
    if (res != null) {
      setState(() => _addedToCalendar = res['isReminded'] == true);
      _showSnack(
        context,
        (res['message'] as String?) ?? 'Calendar reminder updated',
      );
    } else {
      _showSnack(context, provider.error ?? 'Failed to update reminder');
    }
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
                              children: [
                                _buildMetadataCard(),
                                const SizedBox(height: 14),
                                _buildSessionDetailsCard(),
                                const SizedBox(height: 16),
                                _buildConfirmRsvpButton(context),
                                const SizedBox(height: 10),
                                _buildAddToCalendarButton(context),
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
                      'Ward 12 \u2022 Civic Event',
                      style: TextStyle(
                        color: Color(0xFFC7DFEE),
                        fontSize: 13,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 4.5,
                ),
                decoration: BoxDecoration(
                  color: _badgeLavender,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  _badgeLabel,
                  style: const TextStyle(
                    color: _badgeTextPurple,
                    fontSize: 13,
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
              fontSize: 23,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _dateTimeLine,
            style: const TextStyle(
              color: Color(0xFFCDE1EE),
              fontSize: 13.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetadataCard() {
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
          _MetadataRow(
            icon: Icons.location_on_outlined,
            label: 'Venue',
            value: _venue,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 11),
            child: Divider(height: 1, color: _borderColor),
          ),
          _MetadataRow(
            icon: Icons.group_outlined,
            label: 'Chaired by',
            value: _chairedBy,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 11),
            child: Divider(height: 1, color: _borderColor),
          ),
          _MetadataRow(
            icon: Icons.confirmation_number_outlined,
            label: 'Entry',
            value: _entryNote,
          ),
        ],
      ),
    );
  }

  Widget _buildSessionDetailsCard() {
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
            'About this session',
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
              fontSize: 13.5,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Schedule',
            style: TextStyle(
              color: _textPrimary,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          ...List.generate(_scheduleSlots.length, (index) {
            final slot = _scheduleSlots[index];
            return Padding(
              padding: EdgeInsets.only(
                bottom: index == _scheduleSlots.length - 1 ? 0 : 9,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 68,
                    child: RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 13,
                          color: _deepTeal,
                        ),
                        children: [
                          TextSpan(
                            text: '${slot.time} ',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          TextSpan(
                            text: slot.period,
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      slot.description,
                      style: const TextStyle(
                        color: Color(0xFF374151),
                        fontSize: 13.5,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildConfirmRsvpButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: ElevatedButton.icon(
        onPressed: () => _toggleRsvp(context),
        icon: Icon(
          _isRsvpConfirmed
              ? Icons.check_box_rounded
              : Icons.event_available_outlined,
          size: 18,
        ),
        label: Text(
          _isRsvpConfirmed ? 'RSVP Confirmed' : 'Confirm RSVP',
          style: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor:
              _isRsvpConfirmed ? const Color(0xFF156D43) : _deepTeal,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
    );
  }

  Widget _buildAddToCalendarButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 44,
      child: OutlinedButton.icon(
        onPressed: () => _handleAddToCalendar(context),
        icon: Icon(
          _addedToCalendar
              ? Icons.event_available_rounded
              : Icons.calendar_month_outlined,
          size: 17,
        ),
        label: Text(
          _addedToCalendar ? 'Added to calendar' : 'Add to calendar',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: _deepTeal,
          backgroundColor: Colors.white,
          side: const BorderSide(color: Color(0xFFDCE2EC)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
    );
  }

}

class _MetadataRow extends StatelessWidget {
  const _MetadataRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  static const Color _deepTeal = Color(0xFF064E78);
  static const Color _textPrimary = Color(0xFF1F2937);
  static const Color _textSecondary = Color(0xFF6B7280);

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(
            icon,
            color: _deepTeal,
            size: 18,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: _textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  color: _textPrimary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
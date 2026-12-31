import 'package:flutter/material.dart';
import 'package:mla_connect_/navigation/main_shell.dart';
import 'package:mla_connect_/providers/event_provider.dart';
import 'package:mla_connect_/widgets/app_page_header.dart';
import 'package:provider/provider.dart';



class EventTimeSlot {
  const EventTimeSlot({
    required this.range,
    required this.activity,
  });

  final String range;
  final String activity;
}

class ScheduledEventInfo {
  const ScheduledEventInfo({
    this.id,
    required this.dateHeader,
    required this.title,
    required this.startTimeBadge,
    required this.venue,
    required this.slots,
  });

  final String? id;
  final String dateHeader;
  final String title;
  final String startTimeBadge;
  final String venue;
  final List<EventTimeSlot> slots;
}

class EventDateTimePage extends StatefulWidget {
  const EventDateTimePage({super.key});

  @override
  State<EventDateTimePage> createState() => _EventDateTimePageState();
}

class _EventDateTimePageState extends State<EventDateTimePage> {
  static const Color _deepTeal = Color(0xFF064E78);
  static const Color _deepTealDark = Color(0xFF043D5E);
  static const Color _badgeTeal = Color(0xFF0D6291);
  static const Color _pageBg = Color(0xFFF6F7FA);
  static const Color _cardBg = Colors.white;
  static const Color _borderColor = Color(0xFFE4E8EF);
  static const Color _textPrimary = Color(0xFF1F2937);
  static const Color _textSecondary = Color(0xFF6B7280);
  static const Color _eventDayBg = Color(0xFFE3E2FC);
  static const Color _slotBg = Color(0xFFF3F5FA);

  int _selectedDay = 14;
  final Set<int> _remindedDays = <int>{};

  List<int> _highlightedEventDays = [];

  static const List<List<int?>> _calendarWeeks = [
    [13, 14, 15, 16, 17, 18, 19],
    [20, 21, 22, 23, 24, 25, 26],
  ];

  Map<int, ScheduledEventInfo> _eventsByDay = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadCalendar());
  }

  Future<void> _loadCalendar() async {
    final provider = context.read<EventProvider>();
    await provider.fetchEventCalendar(year: 2026, month: 12);
    if (!mounted) return;
    final rawMap = provider.eventsByDay;
    if (rawMap.isEmpty) return;

    final loaded = <int, ScheduledEventInfo>{};
    final days = <int>[];
    rawMap.forEach((dayKey, value) {
      final day = int.tryParse(dayKey);
      final list = (value as List<dynamic>?) ?? [];
      if (day != null && list.isNotEmpty) {
        final e = list.first as Map<String, dynamic>;
        final slotsRaw = (e['timeSlots'] as List<dynamic>?) ?? [];
        days.add(day);
        loaded[day] = ScheduledEventInfo(
          id: e['_id']?.toString(),
          dateHeader: 'Dec $day, 2026',
          title: (e['title'] ?? '').toString(),
          startTimeBadge: (e['startTime'] ?? '').toString(),
          venue: (e['venue'] ?? '').toString(),
          slots: slotsRaw.map((sRaw) {
            final s = sRaw as Map<String, dynamic>;
            return EventTimeSlot(
              range: (s['range'] ?? '').toString(),
              activity: (s['activity'] ?? '').toString(),
            );
          }).toList(),
        );
      }
    });

    if (loaded.isNotEmpty) {
      days.sort();
      setState(() {
        _eventsByDay = loaded;
        _highlightedEventDays = days;
        if (!loaded.containsKey(_selectedDay)) {
          _selectedDay = days.first;
        }
      });
    }
  }

  ScheduledEventInfo get _activeEvent {
    if (_eventsByDay.isEmpty) {
      return const ScheduledEventInfo(
        dateHeader: 'Dec 2026',
        title: 'No scheduled events',
        startTimeBadge: '--:--',
        venue: 'Check back later',
        slots: [],
      );
    }
    return _eventsByDay[_selectedDay] ?? _eventsByDay.values.first;
  }

  Future<void> _toggleReminder(BuildContext context) async {
    final event = _activeEvent;
    if (event.id == null) return;
    final provider = context.read<EventProvider>();
    final res = await provider.toggleReminder(event.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    if (res != null) {
      setState(() {
        if (res['isReminded'] == true) {
          _remindedDays.add(_selectedDay);
        } else {
          _remindedDays.remove(_selectedDay);
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            (res['message'] as String?) ?? 'Reminder updated for ${event.title}',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Failed to update reminder'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final event = _activeEvent;
    final isReminded = _remindedDays.contains(_selectedDay);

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
                                _buildCalendarCard(),
                                const SizedBox(height: 14),
                                _buildSelectedEventCard(
                                  context,
                                  event,
                                  isReminded,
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

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DashboardTopBar(
          showBack: true,
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5.5),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: const Color(0xFFBFDBFE)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.schedule_outlined,
                  color: AppDashboardColors.primaryBlue,
                  size: 13,
                ),
                SizedBox(width: 5),
                Text(
                  'Dec 2026',
                  style: TextStyle(
                    color: AppDashboardColors.primaryBlue,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        const DashboardBannerCard(
          title: 'Event date & time',
          subtitle:
              'Select a highlighted date to view exact session timings and venue hours.',
          icon: Icons.calendar_month_outlined,
        ),
      ],
    );
  }

  Widget _buildCalendarCard() {
    const weekdays = ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'December 2026',
                style: TextStyle(
                  color: _textPrimary,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Row(
                children: [
                  InkWell(
                    onTap: () => _stepEventDay(forward: false),
                    borderRadius: BorderRadius.circular(999),
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(
                        Icons.chevron_left_rounded,
                        size: 19,
                        color: Color(0xFF374151),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () => _stepEventDay(forward: true),
                    borderRadius: BorderRadius.circular(999),
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(
                        Icons.chevron_right_rounded,
                        size: 19,
                        color: Color(0xFF374151),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: weekdays
                .map(
                  (day) => Expanded(
                    child: Center(
                      child: Text(
                        day,
                        style: const TextStyle(
                          color: _textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 10),
          ...List.generate(_calendarWeeks.length, (weekIndex) {
            final week = _calendarWeeks[weekIndex];
            return Padding(
              padding: EdgeInsets.only(
                bottom: weekIndex == _calendarWeeks.length - 1 ? 0 : 8,
              ),
              child: Row(
                children: week.map((day) {
                  if (day == null) {
                    return const Expanded(child: SizedBox(height: 36));
                  }

                  final isSelected = _selectedDay == day;
                  final isHighlighted = _highlightedEventDays.contains(day);

                  Color cellBg = Colors.transparent;
                  Color cellText = const Color(0xFF374151);
                  FontWeight weight = FontWeight.w500;

                  if (isSelected) {
                    cellBg = _deepTeal;
                    cellText = Colors.white;
                    weight = FontWeight.w700;
                  } else if (isHighlighted) {
                    cellBg = _eventDayBg;
                    cellText = _deepTeal;
                    weight = FontWeight.w700;
                  }

                  return Expanded(
                    child: Center(
                      child: InkWell(
                        onTap: () {
                          if (_eventsByDay.containsKey(day)) {
                            setState(() => _selectedDay = day);
                          }
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: cellBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '$day',
                            style: TextStyle(
                              color: cellText,
                              fontSize: 13.5,
                              fontWeight: weight,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            );
          }),
        ],
      ),
    );
  }

  void _stepEventDay({required bool forward}) {
    final currentIdx = _highlightedEventDays.indexOf(_selectedDay);
    if (currentIdx == -1) return;
    final nextIdx = forward
        ? (currentIdx + 1) % _highlightedEventDays.length
        : (currentIdx - 1 + _highlightedEventDays.length) %
            _highlightedEventDays.length;
    setState(() => _selectedDay = _highlightedEventDays[nextIdx]);
  }

  Widget _buildSelectedEventCard(
    BuildContext context,
    ScheduledEventInfo event,
    bool isReminded,
  ) {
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
              Expanded(
                child: Text(
                  event.dateHeader,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _deepTeal,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 3.5,
                ),
                decoration: BoxDecoration(
                  color: _eventDayBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  event.startTimeBadge,
                  style: const TextStyle(
                    color: Color(0xFF5D4EA8),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            event.title,
            style: const TextStyle(
              color: _textPrimary,
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 15,
                color: _deepTeal,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  event.venue,
                  style: const TextStyle(
                    color: _textSecondary,
                    fontSize: 13.5,
                  ),
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: _borderColor),
          ),
          const Text(
            'Time slots',
            style: TextStyle(
              color: _textPrimary,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 9),
          ...List.generate(event.slots.length, (index) {
            final slot = event.slots[index];
            return Padding(
              padding: EdgeInsets.only(
                bottom: index == event.slots.length - 1 ? 0 : 8,
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: _slotBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE1E6F0)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      slot.range,
                      style: const TextStyle(
                        color: _deepTeal,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        slot.activity,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          color: Color(0xFF4B5563),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              onPressed: () => _toggleReminder(context),
              icon: Icon(
                isReminded
                    ? Icons.alarm_on_rounded
                    : Icons.add_alarm_rounded,
                size: 17,
              ),
              label: Text(
                isReminded ? 'Reminder set' : 'Set reminder',
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    isReminded ? const Color(0xFF156D43) : _deepTeal,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
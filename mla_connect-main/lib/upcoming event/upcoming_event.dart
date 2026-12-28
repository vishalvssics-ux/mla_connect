import 'package:flutter/material.dart';
import 'package:mla_connect_/event%20details/event_details.dart';
import 'package:mla_connect_/navigation/main_shell.dart';
import 'package:mla_connect_/providers/event_provider.dart';
import 'package:provider/provider.dart';


enum EventCategory {
  all('All'),
  townhall('Townhall'),
  health('Health'),
  community('Community');

  const EventCategory(this.label);
  final String label;
}

class WardEvent {
  const WardEvent({
    required this.id,
    required this.month,
    required this.day,
    required this.badgeLabel,
    required this.time,
    required this.title,
    required this.venue,
    required this.note,
    required this.category,
  });

  final String id;
  final String month;
  final String day;
  final String badgeLabel;
  final String time;
  final String title;
  final String venue;
  final String note;
  final EventCategory category;
}

class UpcomingEventsPage extends StatefulWidget {
  const UpcomingEventsPage({super.key});

  @override
  State<UpcomingEventsPage> createState() => _UpcomingEventsPageState();
}

class _UpcomingEventsPageState extends State<UpcomingEventsPage> {
  static const Color _deepTeal = Color(0xFF064E78);
  static const Color _deepTealDark = Color(0xFF043D5E);
  static const Color _badgeTeal = Color(0xFF0D6291);
  static const Color _pageBg = Color(0xFFF6F7FA);
  static const Color _cardBg = Colors.white;
  static const Color _borderColor = Color(0xFFE4E8EF);
  static const Color _textPrimary = Color(0xFF1F2937);
  static const Color _textSecondary = Color(0xFF6B7280);
  static const Color _dateTileBg = Color(0xFFE2E5FB);
  static const Color _pillBg = Color(0xFFEEF1F7);

  EventCategory _selectedCategory = EventCategory.all;

  static const List<String> _months = [
    'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
    'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EventProvider>().fetchEvents();
    });
  }

  EventCategory _mapCategory(String cat) {
    switch (cat) {
      case 'Townhall':
        return EventCategory.townhall;
      case 'Health':
        return EventCategory.health;
      case 'Community':
        return EventCategory.community;
      default:
        return EventCategory.all;
    }
  }

  Set<String> get _rsvpedEventIds {
    final raw = context.watch<EventProvider>().events;
    return raw
        .where((e) => e['isRsvped'] == true)
        .map((e) => (e['_id'] ?? '').toString())
        .toSet();
  }

  List<WardEvent> get _events {
    final list = context.watch<EventProvider>().events;
    return list.map((e) {
      final id = (e['_id'] ?? '').toString();
      final dateStr = (e['eventDate'] ?? '').toString();
      final dt = DateTime.tryParse(dateStr) ?? DateTime.now();
      return WardEvent(
        id: id,
        month: _months[dt.month - 1],
        day: dt.day.toString().padLeft(2, '0'),
        badgeLabel: (e['badgeLabel'] ?? e['category'] ?? 'Event').toString(),
        time: (e['startTime'] ?? '').toString(),
        title: (e['title'] ?? '').toString(),
        venue: (e['venue'] ?? '').toString(),
        note: (e['note'] ?? '').toString(),
        category: _mapCategory((e['category'] ?? '').toString()),
      );
    }).toList();
  }

  List<WardEvent> get _filteredEvents {
    if (_selectedCategory == EventCategory.all) {
      return _events;
    }
    return _events
        .where((event) => event.category == _selectedCategory)
        .toList();
  }

  Future<void> _toggleRsvp(BuildContext context, WardEvent event) async {
    final provider = context.read<EventProvider>();
    final res = await provider.toggleRsvp(event.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    if (res != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            (res['message'] as String?) ?? 'RSVP updated for ${event.title}',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Failed to update RSVP'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final visibleEvents = _filteredEvents;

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
                            child: Builder(
                              builder: (context) {
                                final eventProvider =
                                    context.watch<EventProvider>();
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildFilterChips(),
                                    const SizedBox(height: 16),
                                    if (eventProvider.isLoading &&
                                        visibleEvents.isEmpty)
                                      const Padding(
                                        padding:
                                            EdgeInsets.symmetric(vertical: 32),
                                        child: Center(
                                          child: CircularProgressIndicator(),
                                        ),
                                      )
                                    else if (visibleEvents.isEmpty)
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(18),
                                        decoration: BoxDecoration(
                                          color: _cardBg,
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          border:
                                              Border.all(color: _borderColor),
                                        ),
                                        child: Column(
                                          children: [
                                            Text(
                                              eventProvider.error ??
                                                  'No upcoming events found.',
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                color: _textSecondary,
                                                fontSize: 13.5,
                                              ),
                                            ),
                                            const SizedBox(height: 10),
                                            TextButton(
                                              onPressed: () => context
                                                  .read<EventProvider>()
                                                  .fetchEvents(),
                                              child: const Text('Retry'),
                                            ),
                                          ],
                                        ),
                                      )
                                    else
                                      ...List.generate(visibleEvents.length,
                                          (index) {
                                        final event = visibleEvents[index];
                                        return Padding(
                                          padding: EdgeInsets.only(
                                            bottom: index ==
                                                    visibleEvents.length - 1
                                                ? 0
                                                : 12,
                                          ),
                                          child:
                                              _buildEventCard(context, event),
                                        );
                                      }),
                                  ],
                                );
                              },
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
                      'Ward 12 \u2022 Community',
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: _badgeTeal,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      color: Color(0xFF9CD3F5),
                      size: 12.5,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${_events.length} Upcoming',
                      style: const TextStyle(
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
          const Text(
            'Upcoming events',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22.5,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Public hearings, health camps, and neighborhood drives in your ward.',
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

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: EventCategory.values.map((category) {
          final isSelected = _selectedCategory == category;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () => setState(() => _selectedCategory = category),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7.5),
                decoration: BoxDecoration(
                  color: isSelected ? _deepTeal : Colors.white,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: isSelected ? _deepTeal : const Color(0xFFDCE2EC),
                  ),
                ),
                child: Text(
                  category.label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : const Color(0xFF4B5563),
                    fontSize: 13,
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

  Widget _buildEventCard(BuildContext context, WardEvent event) {
    final isRsvped = _rsvpedEventIds.contains(event.id);

    return Material(
      color: _cardBg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => EventDetailsPage(eventId: event.id)),
        ).then((_) {
          if (context.mounted) {
            context.read<EventProvider>().fetchEvents();
          }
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
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 54,
                decoration: BoxDecoration(
                  color: _dateTileBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      event.month,
                      style: const TextStyle(
                        color: _deepTeal,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      event.day,
                      style: const TextStyle(
                        color: _deepTeal,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8.5,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: _pillBg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            event.badgeLabel,
                            style: const TextStyle(
                              color: Color(0xFF4B5563),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          event.time,
                          style: const TextStyle(
                            color: _textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      event.title,
                      style: const TextStyle(
                        color: _textPrimary,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      event.venue,
                      style: const TextStyle(
                        color: _textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 11),
            child: Divider(height: 1, color: _borderColor),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  event.note,
                  style: const TextStyle(
                    color: _textSecondary,
                    fontSize: 13,
                  ),
                ),
              ),
              SizedBox(
                height: 30,
                child: ElevatedButton(
                  onPressed: () => _toggleRsvp(context, event),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isRsvped ? const Color(0xFF156D43) : _deepTeal,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  child: Text(
                    isRsvped ? 'Going' : 'RSVP',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          ],
        ),
      ),
    ));
  }
}
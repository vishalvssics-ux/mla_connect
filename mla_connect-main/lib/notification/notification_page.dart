import 'package:flutter/material.dart';
import 'package:mla_connect_/navigation/main_shell.dart';
import 'package:mla_connect_/services/api_service.dart';



enum NotificationFilter {
  all('All'),
  unread('Unread'),
  complaints('Complaints');

  const NotificationFilter(this.label);
  final String label;
}

class NotificationEntry {
  NotificationEntry({
    required this.id,
    required this.tag,
    required this.timestamp,
    required this.title,
    required this.body,
    required this.icon,
    required this.isComplaint,
    this.isUnread = true,
  });

  final String id;
  final String tag;
  final String timestamp;
  final String title;
  final String body;
  final IconData icon;
  final bool isComplaint;
  bool isUnread;
}

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  static const Color _deepTeal = Color(0xFF064E78);
  static const Color _deepTealDark = Color(0xFF043D5E);
  static const Color _badgeTeal = Color(0xFF0D6291);
  static const Color _pageBg = Color(0xFFF6F7FA);
  static const Color _readCardBg = Colors.white;
  static const Color _unreadCardBg = Color(0xFFE6E3FC);
  static const Color _borderColor = Color(0xFFE4E8EF);
  static const Color _unreadBorderColor = Color(0xFFD6D0F8);
  static const Color _textPrimary = Color(0xFF1F2937);
  static const Color _textSecondary = Color(0xFF6B7280);
  static const Color _tagAccent = Color(0xFF2858A6);

  NotificationFilter _selectedFilter = NotificationFilter.all;

  List<NotificationEntry> _notifications = [
    NotificationEntry(
      id: 'notif-1',
      tag: '#GRV-4821',
      timestamp: '2h ago',
      title: 'Field inspection completed',
      body:
          'Rajesh Kulkarni identified a faulty feeder relay on MG Road; replacement scheduled tonight.',
      icon: Icons.person_add_alt_1_outlined,
      isComplaint: true,
      isUnread: true,
    ),
    NotificationEntry(
      id: 'notif-2',
      tag: 'Ward 12 Notice',
      timestamp: '4h ago',
      title: 'Water supply maintenance',
      body:
          'Scheduled pressure testing Thursday, 6:00 AM \u2013 10:00 AM in Shivaji Nagar.',
      icon: Icons.water_drop_outlined,
      isComplaint: false,
      isUnread: true,
    ),
    NotificationEntry(
      id: 'notif-3',
      tag: 'Event Reminder',
      timestamp: 'Yesterday',
      title: 'Ward 12 Jan Sunwai',
      body:
          'Public hearing starts Sunday, Dec 14 at 10:30 AM at Civic Hall.',
      icon: Icons.calendar_today_outlined,
      isComplaint: false,
      isUnread: true,
    ),
    NotificationEntry(
      id: 'notif-4',
      tag: '#GRV-4790',
      timestamp: 'Dec 06',
      title: 'Complaint marked Resolved',
      body:
          'Sanitation Dept closed your storm drain cleaning request at Gandhi Chowk.',
      icon: Icons.check_circle_outline,
      isComplaint: true,
      isUnread: false,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  IconData _iconFor(String name) {
    switch (name) {
      case 'person_add':
        return Icons.person_add_alt_1_outlined;
      case 'water_drop':
        return Icons.water_drop_outlined;
      case 'calendar_today':
        return Icons.calendar_today_outlined;
      case 'check_circle':
        return Icons.check_circle_outline;
      case 'priority_high':
        return Icons.priority_high_rounded;
      default:
        return Icons.notifications_none_rounded;
    }
  }

  Future<void> _loadNotifications() async {
    try {
      final res = await ApiService.getNotifications();
      final list = (res['notifications'] as List<dynamic>?) ?? [];
      if (!mounted || list.isEmpty) return;
      setState(() {
        _notifications = list.map((raw) {
          final n = raw as Map<String, dynamic>;
          return NotificationEntry(
            id: (n['_id'] ?? '').toString(),
            tag: (n['tag'] ?? 'Ward Notice').toString(),
            timestamp: 'Recent',
            title: (n['title'] ?? '').toString(),
            body: (n['body'] ?? '').toString(),
            icon: _iconFor((n['icon'] ?? '').toString()),
            isComplaint: n['isComplaint'] == true,
            isUnread: n['isUnread'] == true,
          );
        }).toList();
      });
    } catch (_) {
      // Keep fallback notifications
    }
  }

  int get _unreadCount =>
      _notifications.where((item) => item.isUnread).length;

  List<NotificationEntry> get _filteredNotifications {
    switch (_selectedFilter) {
      case NotificationFilter.all:
        return _notifications;
      case NotificationFilter.unread:
        return _notifications.where((item) => item.isUnread).toList();
      case NotificationFilter.complaints:
        return _notifications.where((item) => item.isComplaint).toList();
    }
  }

  Future<void> _markAllRead() async {
    setState(() {
      for (final item in _notifications) {
        item.isUnread = false;
      }
    });
    try {
      await ApiService.markAllNotificationsRead();
    } catch (_) {}
  }

  Future<void> _markAsRead(NotificationEntry item) async {
    if (!item.isUnread) return;
    setState(() => item.isUnread = false);
    if (!item.id.startsWith('notif-')) {
      try {
        await ApiService.markNotificationRead(item.id);
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    final visibleItems = _filteredNotifications;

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
                                _buildFilterBar(),
                                const SizedBox(height: 16),
                                if (visibleItems.isEmpty)
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(24),
                                    decoration: BoxDecoration(
                                      color: _readCardBg,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(color: _borderColor),
                                    ),
                                    child: const Text(
                                      'No notifications in this view.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: _textSecondary,
                                        fontSize: 13,
                                      ),
                                    ),
                                  )
                                else
                                  ...List.generate(visibleItems.length, (index) {
                                    final item = visibleItems[index];
                                    return Padding(
                                      padding: EdgeInsets.only(
                                        bottom: index == visibleItems.length - 1
                                            ? 0
                                            : 12,
                                      ),
                                      child: _buildNotificationCard(item),
                                    );
                                  }),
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
                      'Ward 12 \u2022 Activity',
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5.5),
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
                      Icons.notifications_none_rounded,
                      color: Color(0xFF9CD3F5),
                      size: 13,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '$_unreadCount Unread',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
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
            'Notifications',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Real-time updates on your complaints, ward notices, and upcoming events.',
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

  Widget _buildFilterBar() {
    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: NotificationFilter.values.map((filter) {
                final isSelected = _selectedFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    onTap: () => setState(() => _selectedFilter = filter),
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected ? _deepTeal : Colors.white,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: isSelected
                              ? _deepTeal
                              : const Color(0xFFDCE2EC),
                        ),
                      ),
                      child: Text(
                        filter.label,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF4B5563),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(width: 6),
        GestureDetector(
          onTap: _unreadCount > 0 ? _markAllRead : null,
          child: Text(
            'Mark all read',
            style: TextStyle(
              color: _unreadCount > 0 ? _deepTeal : const Color(0xFF9CA3AF),
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationCard(NotificationEntry item) {
    final bgColor = item.isUnread ? _unreadCardBg : _readCardBg;
    final borderColor = item.isUnread ? _unreadBorderColor : _borderColor;

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () => _markAsRead(item),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: item.isUnread
                      ? Colors.white.withValues(alpha: 0.78)
                      : const Color(0xFFF3F5FA),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  item.icon,
                  size: 17,
                  color: item.isUnread ? _deepTeal : _textSecondary,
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
                        Text(
                          item.tag,
                          style: TextStyle(
                            color: item.isUnread ? _tagAccent : _textSecondary,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          item.timestamp,
                          style: const TextStyle(
                            color: _textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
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
                      item.body,
                      style: const TextStyle(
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

}
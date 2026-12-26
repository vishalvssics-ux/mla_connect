import 'package:flutter/material.dart';
import 'package:mla_connect_/navigation/main_shell.dart';
import 'package:mla_connect_/services/api_service.dart';



enum AnnouncementCategory {
  all('All'),
  utilities('Utilities'),
  traffic('Traffic'),
  health('Health');

  const AnnouncementCategory(this.label);
  final String label;
}

class AnnouncementItem {
  const AnnouncementItem({
    required this.id,
    required this.badgeLabel,
    required this.timestamp,
    required this.title,
    required this.description,
    required this.issuedBy,
    required this.category,
    this.isPriority = false,
  });

  final String id;
  final String badgeLabel;
  final String timestamp;
  final String title;
  final String description;
  final String issuedBy;
  final AnnouncementCategory category;
  final bool isPriority;
}

class ImportantAnnouncementsPage extends StatefulWidget {
  const ImportantAnnouncementsPage({super.key});

  @override
  State<ImportantAnnouncementsPage> createState() =>
      _ImportantAnnouncementsPageState();
}

class _ImportantAnnouncementsPageState
    extends State<ImportantAnnouncementsPage> {
  static const Color _deepTeal = Color(0xFF064E78);
  static const Color _deepTealDark = Color(0xFF043D5E);
  static const Color _badgeTeal = Color(0xFF0D6291);
  static const Color _pageBg = Color(0xFFF6F7FA);
  static const Color _cardBg = Colors.white;
  static const Color _priorityCardBg = Color(0xFFE6E2FB);
  static const Color _borderColor = Color(0xFFE4E8EF);
  static const Color _textPrimary = Color(0xFF1F2937);
  static const Color _textSecondary = Color(0xFF6B7280);
  static const Color _pillBg = Color(0xFFEEF1F7);
  static const Color _priorityText = Color(0xFF2858A6);

  AnnouncementCategory _selectedCategory = AnnouncementCategory.all;

  List<AnnouncementItem> _announcements = [
    const AnnouncementItem(
      id: '1',
      badgeLabel: 'Priority \u2022 Utilities',
      timestamp: '2h ago',
      title: 'Water supply maintenance \u2014 Ward 12',
      description:
          'Pipeline pressure testing scheduled Thursday, 6:00 AM \u2013 10:00 AM across Shivaji Nagar. Please store drinking water in advance.',
      issuedBy: 'Issued by Municipal Water Works',
      category: AnnouncementCategory.utilities,
      isPriority: true,
    ),
    const AnnouncementItem(
      id: '2',
      badgeLabel: 'Traffic & Roads',
      timestamp: 'Yesterday',
      title: 'Night traffic diversion on MG Road',
      description:
          'Metro pillar inspection between 11:00 PM and 5:00 AM tonight. Vehicles will be routed via Station Road bypass.',
      issuedBy: 'Issued by City Traffic Engineering',
      category: AnnouncementCategory.traffic,
    ),
    const AnnouncementItem(
      id: '3',
      badgeLabel: 'Public Health',
      timestamp: 'Dec 07',
      title: 'Door-to-door dengue awareness drive',
      description:
          'Sanitation and health teams will inspect overhead tanks in Shivaji Nagar and Gandhi Chowk this Saturday from 8:00 AM.',
      issuedBy: 'Issued by Ward Health Office',
      category: AnnouncementCategory.health,
    ),
    const AnnouncementItem(
      id: '4',
      badgeLabel: 'Revenue & Tax',
      timestamp: 'Dec 04',
      title: 'Property tax early-bird rebate',
      description:
          'Pay FY 2026\u201327 municipal property tax online before December 31 to receive an automatic 5% early-payment rebate.',
      issuedBy: 'Issued by Municipal Revenue Dept',
      category: AnnouncementCategory.all,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadAnnouncements();
  }

  AnnouncementCategory _mapCategory(String cat) {
    switch (cat) {
      case 'Utilities':
        return AnnouncementCategory.utilities;
      case 'Traffic':
        return AnnouncementCategory.traffic;
      case 'Health':
        return AnnouncementCategory.health;
      default:
        return AnnouncementCategory.all;
    }
  }

  Future<void> _loadAnnouncements() async {
    try {
      final res = await ApiService.getAnnouncements();
      final list = (res['announcements'] as List<dynamic>?) ?? [];
      if (!mounted || list.isEmpty) return;
      setState(() {
        _announcements = list.map((raw) {
          final a = raw as Map<String, dynamic>;
          return AnnouncementItem(
            id: (a['_id'] ?? '').toString(),
            badgeLabel: (a['badgeLabel'] ?? a['category'] ?? 'Notice').toString(),
            timestamp: 'Active',
            title: (a['title'] ?? '').toString(),
            description: (a['description'] ?? '').toString(),
            issuedBy: (a['issuedBy'] ?? 'Issued by Municipal Office').toString(),
            category: _mapCategory((a['category'] ?? '').toString()),
            isPriority: a['isPriority'] == true,
          );
        }).toList();
      });
    } catch (_) {
      // Keep fallback announcements
    }
  }

  List<AnnouncementItem> get _filteredAnnouncements {
    if (_selectedCategory == AnnouncementCategory.all) {
      return _announcements;
    }
    return _announcements
        .where((item) => item.category == _selectedCategory)
        .toList();
  }

  void _showNoticeDetails(BuildContext context, AnnouncementItem item) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD1D5DB),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _CategoryBadge(
                    label: item.badgeLabel,
                    isPriority: item.isPriority,
                  ),
                  Text(
                    item.timestamp,
                    style: const TextStyle(
                      color: _textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                item.title,
                style: const TextStyle(
                  color: _textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                item.description,
                style: const TextStyle(
                  color: Color(0xFF374151),
                  fontSize: 13.5,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                item.issuedBy,
                style: const TextStyle(
                  color: _textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleItems = _filteredAnnouncements;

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
                          _buildTopHeader(context),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildFilterChips(),
                                const SizedBox(height: 16),
                                if (visibleItems.isEmpty)
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(24),
                                    decoration: BoxDecoration(
                                      color: _cardBg,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(color: _borderColor),
                                    ),
                                    child: const Text(
                                      'No active notices in this category right now.',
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
                                      child: _buildAnnouncementCard(
                                        context,
                                        item,
                                      ),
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

  Widget _buildTopHeader(BuildContext context) {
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
                      'Ward 12 \u2022 Civic Notices',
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
                      Icons.campaign_outlined,
                      color: Color(0xFF9CD3F5),
                      size: 13,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${_announcements.length} Active',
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
            'Important announcements',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22.5,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Official municipal advisories, utility schedules, and ward alerts.',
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

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: AnnouncementCategory.values.map((category) {
          final isSelected = _selectedCategory == category;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () => setState(() => _selectedCategory = category),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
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
                    fontSize: 12,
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

  Widget _buildAnnouncementCard(BuildContext context, AnnouncementItem item) {
    final bgColor = item.isPriority ? _priorityCardBg : _cardBg;

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () => _showNoticeDetails(context, item),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: item.isPriority ? const Color(0xFFD5CEF8) : _borderColor,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _CategoryBadge(
                    label: item.badgeLabel,
                    isPriority: item.isPriority,
                  ),
                  Text(
                    item.timestamp,
                    style: const TextStyle(
                      color: _textSecondary,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              Text(
                item.title,
                style: const TextStyle(
                  color: _textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                item.description,
                style: const TextStyle(
                  color: Color(0xFF4B5563),
                  fontSize: 12,
                  height: 1.42,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                item.issuedBy,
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

}

class _CategoryBadge extends StatelessWidget {
  const _CategoryBadge({
    required this.label,
    required this.isPriority,
  });

  final String label;
  final bool isPriority;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: isPriority
            ? Colors.white.withValues(alpha: 0.72)
            : const Color(0xFFEEF1F7),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isPriority) ...[
            const Icon(
              Icons.push_pin_outlined,
              size: 12,
              color: Color(0xFF2858A6),
            ),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: isPriority
                  ? const Color(0xFF2858A6)
                  : const Color(0xFF4B5563),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:mla_connect_/services/api_client.dart';
import 'package:mla_connect_/services/api_service.dart';


enum ProgrammeCategory {
  all('All'),
  outreach('Outreach'),
  development('Development'),
  youth('Youth');

  const ProgrammeCategory(this.label);
  final String label;
}

enum ProgrammeActionType {
  bookSlot('Book slot', 'Slot booked'),
  progressOnly('', ''),
  register('Register', 'Registered');

  const ProgrammeActionType(this.buttonLabel, this.confirmedLabel);
  final String buttonLabel;
  final String confirmedLabel;
}

class MlaProgrammeItem {
  const MlaProgrammeItem({
    required this.id,
    required this.badgeLabel,
    required this.topRightMeta,
    required this.title,
    required this.description,
    required this.leftFooterText,
    required this.category,
    required this.actionType,
    this.rightStatusText,
  });

  final String id;
  final String badgeLabel;
  final String topRightMeta;
  final String title;
  final String description;
  final String leftFooterText;
  final ProgrammeCategory category;
  final ProgrammeActionType actionType;
  final String? rightStatusText;
}

class MlaProgrammesPage extends StatefulWidget {
  const MlaProgrammesPage({super.key});

  @override
  State<MlaProgrammesPage> createState() => _MlaProgrammesPageState();
}

class _MlaProgrammesPageState extends State<MlaProgrammesPage> {
  static const Color _deepTeal = Color(0xFF064E78);
  static const Color _deepTealDark = Color(0xFF043D5E);
  static const Color _badgeTeal = Color(0xFF0D6291);
  static const Color _pageBg = Color(0xFFF6F7FA);
  static const Color _cardBg = Colors.white;
  static const Color _borderColor = Color(0xFFE4E8EF);
  static const Color _textPrimary = Color(0xFF1F2937);
  static const Color _textSecondary = Color(0xFF6B7280);
  static const Color _mlaBannerBg = Color(0xFFE2E0FB);
  static const Color _badgeLavender = Color(0xFFE4E0FB);
  static const Color _badgeTextPurple = Color(0xFF5D4EA8);

  ProgrammeCategory _selectedCategory = ProgrammeCategory.all;
  int _selectedNavIndex = 0;
  final Set<String> _completedActionIds = <String>{};

  List<MlaProgrammeItem> _programmes = [
    const MlaProgrammeItem(
      id: 'prog-1',
      badgeLabel: 'Outreach',
      topRightMeta: 'Dec 16 \u2022 10:00 AM',
      title: 'MLA Jan Darbar & Grievance Desk',
      description:
          'Direct citizen interaction for ward infrastructure, ration card, and civic utility issues.',
      leftFooterText: 'Constituency Office, Shivaji Nagar',
      category: ProgrammeCategory.outreach,
      actionType: ProgrammeActionType.bookSlot,
    ),
    const MlaProgrammeItem(
      id: 'prog-2',
      badgeLabel: 'MLALAD Work',
      topRightMeta: '\u20B945L Allocated',
      title: 'Solar Streetlight Drive \u2014 Ward 12',
      description:
          'Installing 120 solar LED poles across internal lanes in Shivaji Nagar and Gandhi Chowk.',
      leftFooterText: '78 of 120 poles installed',
      category: ProgrammeCategory.development,
      actionType: ProgrammeActionType.progressOnly,
      rightStatusText: 'In Progress',
    ),
    const MlaProgrammeItem(
      id: 'prog-3',
      badgeLabel: 'Youth',
      topRightMeta: 'Dec 22 \u2022 9:30 AM',
      title: 'Constituency Skill & Job Fair',
      description:
          'Free career counselling and on-spot interviews with 25 local employers for graduates.',
      leftFooterText: 'Municipal Sports Complex',
      category: ProgrammeCategory.youth,
      actionType: ProgrammeActionType.register,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadProgrammes();
  }

  ProgrammeCategory _mapCategory(String cat) {
    switch (cat) {
      case 'Outreach':
        return ProgrammeCategory.outreach;
      case 'Development':
        return ProgrammeCategory.development;
      case 'Youth':
        return ProgrammeCategory.youth;
      default:
        return ProgrammeCategory.all;
    }
  }

  ProgrammeActionType _mapAction(String action) {
    switch (action) {
      case 'bookSlot':
        return ProgrammeActionType.bookSlot;
      case 'progressOnly':
        return ProgrammeActionType.progressOnly;
      default:
        return ProgrammeActionType.register;
    }
  }

  Future<void> _loadProgrammes() async {
    try {
      final res = await ApiService.getMlaProgrammes();
      final list = (res['programmes'] as List<dynamic>?) ?? [];
      if (!mounted || list.isEmpty) return;
      final loaded = <MlaProgrammeItem>[];
      final joined = <String>{};
      for (final raw in list) {
        final p = raw as Map<String, dynamic>;
        final id = (p['_id'] ?? '').toString();
        if (p['isParticipating'] == true) joined.add(id);
        loaded.add(
          MlaProgrammeItem(
            id: id,
            badgeLabel: (p['badgeLabel'] ?? p['category'] ?? 'Programme').toString(),
            topRightMeta: (p['topRightMeta'] ?? '').toString(),
            title: (p['title'] ?? '').toString(),
            description: (p['description'] ?? '').toString(),
            leftFooterText: (p['leftFooterText'] ?? '').toString(),
            category: _mapCategory((p['category'] ?? '').toString()),
            actionType: _mapAction((p['actionType'] ?? 'register').toString()),
            rightStatusText: p['rightStatusText']?.toString(),
          ),
        );
      }
      setState(() {
        _programmes = loaded;
        _completedActionIds
          ..clear()
          ..addAll(joined);
      });
    } catch (_) {
      // Fallback to local programmes
    }
  }

  List<MlaProgrammeItem> get _filteredProgrammes {
    if (_selectedCategory == ProgrammeCategory.all) {
      return _programmes;
    }
    return _programmes
        .where((item) => item.category == _selectedCategory)
        .toList();
  }

  Future<void> _handleAction(BuildContext context, MlaProgrammeItem item) async {
    if (!item.id.startsWith('prog-')) {
      try {
        final res = await ApiService.toggleProgrammeParticipation(item.id);
        if (!mounted) return;
        setState(() {
          if (res['isParticipating'] == true) {
            _completedActionIds.add(item.id);
          } else {
            _completedActionIds.remove(item.id);
          }
        });
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              (res['message'] as String?) ?? 'Updated for ${item.title}',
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

    setState(() {
      if (_completedActionIds.contains(item.id)) {
        _completedActionIds.remove(item.id);
      } else {
        _completedActionIds.add(item.id);
      }
    });

    final isDone = _completedActionIds.contains(item.id);
    final message = item.actionType == ProgrammeActionType.bookSlot
        ? (isDone
            ? 'Slot booked for ${item.title}'
            : 'Slot booking cancelled for ${item.title}')
        : (isDone
            ? 'Registered for ${item.title}'
            : 'Registration cancelled for ${item.title}');

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleProgrammes = _filteredProgrammes;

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
                                _buildMlaProfileBanner(),
                                const SizedBox(height: 14),
                                _buildFilterChips(),
                                const SizedBox(height: 16),
                                ...List.generate(visibleProgrammes.length, (
                                  index,
                                ) {
                                  final item = visibleProgrammes[index];
                                  return Padding(
                                    padding: EdgeInsets.only(
                                      bottom: index ==
                                              visibleProgrammes.length - 1
                                          ? 0
                                          : 12,
                                    ),
                                    child: _buildProgrammeCard(context, item),
                                  );
                                }),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  _buildBottomNavBar(),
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
                      'Constituency \u2022 Ward 12',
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
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.account_balance_outlined,
                      color: Color(0xFF9CD3F5),
                      size: 12.5,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'MLA Desk',
                      style: TextStyle(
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
            'MLA programmes',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Constituency outreach, MLALAD development works, and public darbar schedules.',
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

  Widget _buildMlaProfileBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _mlaBannerBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD4D0F8)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: _deepTeal,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Text(
              'VD',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Vikramaditya Deshpande',
                  style: TextStyle(
                    color: _textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'MLA \u2022 Central Constituency',
                  style: TextStyle(
                    color: _textSecondary,
                    fontSize: 11.5,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Next Jan Darbar: Dec 16, 10:00 AM',
                  style: TextStyle(
                    color: _deepTeal,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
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
        children: ProgrammeCategory.values.map((category) {
          final isSelected = _selectedCategory == category;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () => setState(() => _selectedCategory = category),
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
                  category.label,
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

  Widget _buildProgrammeCard(BuildContext context, MlaProgrammeItem item) {
    final isActionDone = _completedActionIds.contains(item.id);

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
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 3.5,
                ),
                decoration: BoxDecoration(
                  color: _badgeLavender,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  item.badgeLabel,
                  style: const TextStyle(
                    color: _badgeTextPurple,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                item.topRightMeta,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  color: _deepTeal,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.title,
            style: const TextStyle(
              color: _textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w700,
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
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 11),
            child: Divider(height: 1, color: _borderColor),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  item.leftFooterText,
                  style: const TextStyle(
                    color: _textSecondary,
                    fontSize: 11.5,
                  ),
                ),
              ),
              if (item.actionType == ProgrammeActionType.progressOnly)
                Text(
                  item.rightStatusText ?? '',
                  style: const TextStyle(
                    color: _deepTeal,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                )
              else
                SizedBox(
                  height: 30,
                  child: ElevatedButton(
                    onPressed: () => _handleAction(context, item),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          isActionDone ? const Color(0xFF156D43) : _deepTeal,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    child: Text(
                      isActionDone
                          ? item.actionType.confirmedLabel
                          : item.actionType.buttonLabel,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavBar() {
    const items = [
      (icon: Icons.home_rounded, label: 'Home'),
      (icon: Icons.assignment_outlined, label: 'Complaints'),
      (icon: Icons.account_balance_wallet_outlined, label: 'Schemes'),
      (icon: Icons.grid_view_rounded, label: 'Menu'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: _borderColor)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (index) {
          final isSelected = _selectedNavIndex == index;
          final color = isSelected ? _deepTeal : _textSecondary;
          return Expanded(
            child: InkWell(
              onTap: () => setState(() => _selectedNavIndex = index),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(items[index].icon, size: 20, color: color),
                  const SizedBox(height: 3),
                  Text(
                    items[index].label,
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
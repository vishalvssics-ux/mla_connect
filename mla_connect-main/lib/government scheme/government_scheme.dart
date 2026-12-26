import 'package:flutter/material.dart';
import 'package:mla_connect_/navigation/main_shell.dart';
import 'package:mla_connect_/notification/notification_page.dart';
import 'package:mla_connect_/schemes&scholarship/schems_scholarship.dart';
import 'package:mla_connect_/services/api_service.dart';



enum SchemeCategory {
  all('All'),
  housing('Housing'),
  health('Health'),
  livelihood('Livelihood'),
  senior('Senior');

  const SchemeCategory(this.label);
  final String label;
}

class WelfareScheme {
  const WelfareScheme({
    required this.id,
    required this.badgeLabel,
    required this.statusLabel,
    required this.title,
    required this.description,
    required this.department,
    required this.category,
  });

  final String id;
  final String badgeLabel;
  final String statusLabel;
  final String title;
  final String description;
  final String department;
  final SchemeCategory category;
}

class GovernmentSchemesPage extends StatefulWidget {
  const GovernmentSchemesPage({super.key});

  @override
  State<GovernmentSchemesPage> createState() => _GovernmentSchemesPageState();
}

class _GovernmentSchemesPageState extends State<GovernmentSchemesPage> {
  static const Color _deepTeal = Color(0xFF064E78);
  static const Color _deepTealDark = Color(0xFF043D5E);
  static const Color _pageBg = Color(0xFFF6F7FA);
  static const Color _cardBg = Colors.white;
  static const Color _borderColor = Color(0xFFE4E8EF);
  static const Color _textPrimary = Color(0xFF1F2937);
  static const Color _textSecondary = Color(0xFF6B7280);
  static const Color _badgeLavender = Color(0xFFE4E0FB);
  static const Color _badgeTextPurple = Color(0xFF5D4EA8);

  final TextEditingController _searchController = TextEditingController();
  SchemeCategory _selectedCategory = SchemeCategory.all;
  String _searchQuery = '';

  List<WelfareScheme> _schemes = [
    const WelfareScheme(
      id: 'sch-1',
      badgeLabel: 'Housing',
      statusLabel: 'Open',
      title: 'PM Awas Urban Housing Grant',
      description:
          'Interest subsidy and construction support up to \u20B92.5L for eligible urban households.',
      department: 'Municipal Housing Cell',
      category: SchemeCategory.housing,
    ),
    const WelfareScheme(
      id: 'sch-2',
      badgeLabel: 'Health',
      statusLabel: 'Open',
      title: 'Ayushman Civic Health Cover',
      description:
          'Cashless hospitalisation coverage up to \u20B95L per family annually at empanelled hospitals.',
      department: 'Ward Health Office',
      category: SchemeCategory.health,
    ),
    const WelfareScheme(
      id: 'sch-3',
      badgeLabel: 'Livelihood',
      statusLabel: 'Open',
      title: 'PM SVANidhi Vendor Credit',
      description:
          'Collateral-free working capital micro-loans starting at \u20B910,000 for street vendors.',
      department: 'Urban Livelihood Mission',
      category: SchemeCategory.livelihood,
    ),
    const WelfareScheme(
      id: 'sch-4',
      badgeLabel: 'Senior',
      statusLabel: 'Open',
      title: 'Senior Citizen Pension Support',
      description:
          'Monthly direct-benefit financial assistance for eligible residents aged 60 and above.',
      department: 'Social Welfare Dept',
      category: SchemeCategory.senior,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadSchemes();
  }

  SchemeCategory _mapCategory(String cat) {
    switch (cat) {
      case 'Housing':
        return SchemeCategory.housing;
      case 'Health':
        return SchemeCategory.health;
      case 'Livelihood':
        return SchemeCategory.livelihood;
      case 'Senior':
        return SchemeCategory.senior;
      default:
        return SchemeCategory.all;
    }
  }

  Future<void> _loadSchemes() async {
    try {
      final res = await ApiService.getSchemes(kind: 'scheme');
      final list = (res['schemes'] as List<dynamic>?) ?? [];
      if (!mounted || list.isEmpty) return;
      setState(() {
        _schemes = list.map((raw) {
          final s = raw as Map<String, dynamic>;
          return WelfareScheme(
            id: (s['_id'] ?? '').toString(),
            badgeLabel: (s['badgeLabel'] ?? s['category'] ?? 'Scheme').toString(),
            statusLabel: (s['status'] ?? 'Open').toString(),
            title: (s['title'] ?? '').toString(),
            description: (s['description'] ?? '').toString(),
            department: (s['department'] ?? '').toString(),
            category: _mapCategory((s['category'] ?? '').toString()),
          );
        }).toList();
      });
    } catch (_) {
      // Fallback to local list if offline
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<WelfareScheme> get _filteredSchemes {
    return _schemes.where((scheme) {
      final matchesCategory =
          _selectedCategory == SchemeCategory.all ||
              scheme.category == _selectedCategory;
      final query = _searchQuery.trim().toLowerCase();
      final matchesQuery = query.isEmpty ||
          scheme.title.toLowerCase().contains(query) ||
          scheme.description.toLowerCase().contains(query) ||
          scheme.department.toLowerCase().contains(query) ||
          scheme.badgeLabel.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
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
    final visibleSchemes = _filteredSchemes;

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
                                const SizedBox(height: 16),
                                if (visibleSchemes.isEmpty)
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(24),
                                    decoration: BoxDecoration(
                                      color: _cardBg,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(color: _borderColor),
                                    ),
                                    child: const Text(
                                      'No matching schemes found.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: _textSecondary,
                                        fontSize: 13,
                                      ),
                                    ),
                                  )
                                else
                                  ...List.generate(visibleSchemes.length, (
                                    index,
                                  ) {
                                    final scheme = visibleSchemes[index];
                                    return Padding(
                                      padding: EdgeInsets.only(
                                        bottom: index ==
                                                visibleSchemes.length - 1
                                            ? 0
                                            : 12,
                                      ),
                                      child: _buildSchemeCard(context, scheme),
                                    );
                                  }),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const AppBottomNavBar(selectedIndex: AppNavigation.schemesTab),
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
                      'Ward 12 \u2022 Welfare Portal',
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
            'Government schemes',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Explore municipal and central welfare programs, check eligibility, and apply online.',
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
          hintText: 'Search schemes or benefits',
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
        children: SchemeCategory.values.map((category) {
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

  Widget _buildSchemeCard(BuildContext context, WelfareScheme scheme) {
    return Material(
      color: _cardBg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SchemeScholarshipDetailPage(schemeId: scheme.id),
          ),
        ),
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
                      scheme.badgeLabel,
                      style: const TextStyle(
                        color: _badgeTextPurple,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    scheme.statusLabel,
                    style: const TextStyle(
                      color: _deepTeal,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                scheme.title,
                style: const TextStyle(
                  color: _textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                scheme.description,
                style: const TextStyle(
                  color: Color(0xFF4B5563),
                  fontSize: 12,
                  height: 1.42,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      scheme.department,
                      style: const TextStyle(
                        color: _textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                  ),
                  const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'View details',
                        style: TextStyle(
                          color: _deepTeal,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 2),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: _deepTeal,
                        size: 17,
                      ),
                    ],
                  ),
                ],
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
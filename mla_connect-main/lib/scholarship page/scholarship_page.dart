import 'package:flutter/material.dart';
import 'package:mla_connect_/navigation/main_shell.dart';
import 'package:mla_connect_/schemes&scholarship/schems_scholarship.dart';
import 'package:mla_connect_/services/api_service.dart';



enum ScholarshipCategory {
  all('All'),
  college('College'),
  school('School'),
  skillIti('Skill & ITI');

  const ScholarshipCategory(this.label);
  final String label;
}

class ScholarshipGrant {
  const ScholarshipGrant({
    required this.id,
    required this.badgeLabel,
    required this.amountText,
    required this.title,
    required this.description,
    required this.deadlineText,
    required this.category,
  });

  final String id;
  final String badgeLabel;
  final String amountText;
  final String title;
  final String description;
  final String deadlineText;
  final ScholarshipCategory category;
}

class ScholarshipsPage extends StatefulWidget {
  const ScholarshipsPage({super.key});

  @override
  State<ScholarshipsPage> createState() => _ScholarshipsPageState();
}

class _ScholarshipsPageState extends State<ScholarshipsPage> {
  static const Color _deepTeal = Color(0xFF064E78);
  static const Color _deepTealDark = Color(0xFF043D5E);
  static const Color _badgeTeal = Color(0xFF0D6291);
  static const Color _pageBg = Color(0xFFF6F7FA);
  static const Color _cardBg = Colors.white;
  static const Color _borderColor = Color(0xFFE4E8EF);
  static const Color _textPrimary = Color(0xFF1F2937);
  static const Color _textSecondary = Color(0xFF6B7280);
  static const Color _badgeLavender = Color(0xFFE4E0FB);
  static const Color _badgeTextPurple = Color(0xFF5D4EA8);

  final TextEditingController _searchController = TextEditingController();
  ScholarshipCategory _selectedCategory = ScholarshipCategory.all;
  String _searchQuery = '';

  List<ScholarshipGrant> _scholarships = [
    const ScholarshipGrant(
      id: 'grant-1',
      badgeLabel: 'College',
      amountText: '\u20B925,000 / yr',
      title: 'Youth Merit Scholarship',
      description:
          'For undergraduate students in Ward 12 with 80%+ marks in Class 12 board exams.',
      deadlineText: 'Deadline: Dec 31',
      category: ScholarshipCategory.college,
    ),
    const ScholarshipGrant(
      id: 'grant-2',
      badgeLabel: 'School',
      amountText: '\u20B912,000 / yr',
      title: 'Municipal Girls Education Grant',
      description:
          'Annual tuition and textbook allowance for Classes 9\u201312 in municipal or aided schools.',
      deadlineText: 'Deadline: Jan 15',
      category: ScholarshipCategory.school,
    ),
    const ScholarshipGrant(
      id: 'grant-3',
      badgeLabel: 'Skill & ITI',
      amountText: '\u20B91,500 / mo',
      title: 'Digital Skill & ITI Stipend',
      description:
          'Monthly training stipend for youth enrolled in certified vocational and IT programs.',
      deadlineText: 'Deadline: Jan 20',
      category: ScholarshipCategory.skillIti,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadScholarships();
  }

  ScholarshipCategory _mapCategory(String cat) {
    switch (cat) {
      case 'College':
        return ScholarshipCategory.college;
      case 'School':
        return ScholarshipCategory.school;
      case 'Skill & ITI':
        return ScholarshipCategory.skillIti;
      default:
        return ScholarshipCategory.all;
    }
  }

  Future<void> _loadScholarships() async {
    try {
      final res = await ApiService.getScholarships();
      final list = (res['schemes'] as List<dynamic>?) ?? [];
      if (!mounted || list.isEmpty) return;
      setState(() {
        _scholarships = list.map((raw) {
          final s = raw as Map<String, dynamic>;
          return ScholarshipGrant(
            id: (s['_id'] ?? '').toString(),
            badgeLabel: (s['badgeLabel'] ?? s['category'] ?? 'Scholarship').toString(),
            amountText: (s['benefitAmount'] ?? '').toString(),
            title: (s['title'] ?? '').toString(),
            description: (s['description'] ?? '').toString(),
            deadlineText: (s['deadline'] ?? s['applicationWindow'] ?? '').toString(),
            category: _mapCategory((s['category'] ?? '').toString()),
          );
        }).toList();
      });
    } catch (_) {
      // Fallback to local list
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ScholarshipGrant> get _filteredScholarships {
    return _scholarships.where((grant) {
      final matchesCategory =
          _selectedCategory == ScholarshipCategory.all ||
              grant.category == _selectedCategory;
      final query = _searchQuery.trim().toLowerCase();
      final matchesQuery = query.isEmpty ||
          grant.title.toLowerCase().contains(query) ||
          grant.description.toLowerCase().contains(query) ||
          grant.badgeLabel.toLowerCase().contains(query) ||
          grant.amountText.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final visibleGrants = _filteredScholarships;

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
                                if (visibleGrants.isEmpty)
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(24),
                                    decoration: BoxDecoration(
                                      color: _cardBg,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(color: _borderColor),
                                    ),
                                    child: const Text(
                                      'No matching scholarships or grants found.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: _textSecondary,
                                        fontSize: 13,
                                      ),
                                    ),
                                  )
                                else
                                  ...List.generate(visibleGrants.length, (
                                    index,
                                  ) {
                                    final grant = visibleGrants[index];
                                    return Padding(
                                      padding: EdgeInsets.only(
                                        bottom: index ==
                                                visibleGrants.length - 1
                                            ? 0
                                            : 12,
                                      ),
                                      child: _buildScholarshipCard(
                                        context,
                                        grant,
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
                      'Ward 12 \u2022 Education Grants',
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
                      Icons.school_outlined,
                      color: Color(0xFF9CD3F5),
                      size: 13,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${_scholarships.length} Open',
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
            'Scholarships',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Municipal merit awards, tuition grants, and skill stipends for students.',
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
          hintText: 'Search scholarships or grants',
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
        children: ScholarshipCategory.values.map((category) {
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

  Widget _buildScholarshipCard(BuildContext context, ScholarshipGrant grant) {
    return Material(
      color: _cardBg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SchemeScholarshipDetailPage(schemeId: grant.id),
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
                      grant.badgeLabel,
                      style: const TextStyle(
                        color: _badgeTextPurple,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    grant.amountText,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      color: _deepTeal,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                grant.title,
                style: const TextStyle(
                  color: _textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                grant.description,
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
                      grant.deadlineText,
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
                        'Apply now',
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
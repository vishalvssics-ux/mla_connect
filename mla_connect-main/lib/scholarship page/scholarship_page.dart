import 'package:flutter/material.dart';
import 'package:mla_connect_/navigation/main_shell.dart';
import 'package:mla_connect_/providers/scheme_provider.dart';
import 'package:mla_connect_/schemes&scholarship/schems_scholarship.dart';
import 'package:mla_connect_/widgets/app_page_header.dart';
import 'package:provider/provider.dart';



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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SchemeProvider>().fetchScholarships();
    });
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

  List<ScholarshipGrant> get _scholarships {
    final list = context.watch<SchemeProvider>().scholarships;
    return list.map((s) {
      return ScholarshipGrant(
        id: (s['_id'] ?? '').toString(),
        badgeLabel:
            (s['badgeLabel'] ?? s['category'] ?? 'Scholarship').toString(),
        amountText: (s['benefitAmount'] ?? '').toString(),
        title: (s['title'] ?? '').toString(),
        description: (s['description'] ?? '').toString(),
        deadlineText:
            (s['deadline'] ?? s['applicationWindow'] ?? '').toString(),
        category: _mapCategory((s['category'] ?? '').toString()),
      );
    }).toList();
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
                                        fontSize: 14,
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
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.school_outlined,
                  color: AppDashboardColors.primaryBlue,
                  size: 14,
                ),
                const SizedBox(width: 5),
                Text(
                  '${_scholarships.length} Open',
                  style: const TextStyle(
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
          title: 'Scholarships',
          subtitle:
              'Municipal merit awards, tuition grants, and skill stipends for students.',
          icon: Icons.school_outlined,
        ),
      ],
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
        style: const TextStyle(color: _textPrimary, fontSize: 14),
        decoration: InputDecoration(
          hintText: 'Search scholarships or grants',
          hintStyle: const TextStyle(color: _textSecondary, fontSize: 13.5),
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
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    grant.amountText,
                    style: const TextStyle(
                      color: _deepTeal,
                      fontSize: 13.5,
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
                  fontSize: 13.5,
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
                        fontSize: 13,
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
                          fontSize: 13.5,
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
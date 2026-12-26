import 'package:flutter/material.dart';
import 'package:mla_connect_/navigation/main_shell.dart';
import 'package:mla_connect_/services/api_client.dart';
import 'package:mla_connect_/services/api_service.dart';



class SchemeScholarshipDetailPage extends StatefulWidget {
  const SchemeScholarshipDetailPage({super.key, this.schemeId});

  final String? schemeId;

  @override
  State<SchemeScholarshipDetailPage> createState() =>
      _SchemeScholarshipDetailPageState();
}

class _SchemeScholarshipDetailPageState
    extends State<SchemeScholarshipDetailPage> {
  static const Color _deepTeal = Color(0xFF064E78);
  static const Color _deepTealDark = Color(0xFF043D5E);
  static const Color _pageBg = Color(0xFFF6F7FA);
  static const Color _cardBg = Colors.white;
  static const Color _borderColor = Color(0xFFE4E8EF);
  static const Color _textPrimary = Color(0xFF1F2937);
  static const Color _badgeLavender = Color(0xFFE2E0FA);
  static const Color _badgeTextPurple = Color(0xFF5D4EA8);
  static const Color _docChipBg = Color(0xFFF3F5FA);

  String? _loadedId;
  String _badgeLabel = 'Scholarship';
  String _title = 'Youth Merit Scholarship';
  String _subtitle = '\u20B925,000 / year \u2022 Apply before Dec 31, 2026';
  String _benefitDetails = '\u20B925,000 annual direct bank transfer (DBT)';
  String _department = 'Municipal Education & Youth Welfare';
  String _applicationWindow = 'Nov 15 \u2013 Dec 31, 2026';

  bool _isSaved = false;
  bool _hasApplied = false;

  List<String> _eligibilityCriteria = [
    'Resident within municipal ward limits for at least 2 years.',
    'Minimum 80% aggregate in Class 12 board examination.',
    'Family annual income under \u20B94,50,000.',
  ];

  List<({IconData icon, String label})> _requiredDocuments = [
    (icon: Icons.badge_outlined, label: 'Citizen ID'),
    (icon: Icons.description_outlined, label: 'Marksheet'),
    (icon: Icons.receipt_long_outlined, label: 'Income cert'),
    (icon: Icons.account_balance_outlined, label: 'Bank passbook'),
  ];

  @override
  void initState() {
    super.initState();
    _loadSchemeDetails();
  }

  Future<void> _loadSchemeDetails() async {
    try {
      Map<String, dynamic>? scheme;
      if (widget.schemeId != null &&
          widget.schemeId!.isNotEmpty &&
          !widget.schemeId!.startsWith('sch-') &&
          !widget.schemeId!.startsWith('grant-')) {
        final res = await ApiService.getSchemeById(widget.schemeId!);
        scheme = res['scheme'] as Map<String, dynamic>?;
      } else {
        final res = await ApiService.getScholarships();
        final list = (res['schemes'] as List<dynamic>?) ?? [];
        if (list.isNotEmpty) scheme = list.first as Map<String, dynamic>;
      }
      if (!mounted || scheme == null) return;
      final s = scheme;
      setState(() {
        _loadedId = s['_id']?.toString();
        _badgeLabel = (s['badgeLabel'] ?? _badgeLabel).toString();
        _title = (s['title'] ?? _title).toString();
        final amount = (s['benefitAmount'] ?? '').toString();
        final deadline = (s['deadline'] ?? s['applicationWindow'] ?? '').toString();
        if (amount.isNotEmpty || deadline.isNotEmpty) {
          _subtitle = [amount, deadline].where((e) => e.isNotEmpty).join(' \u2022 ');
        }
        _benefitDetails = (s['benefitDetails'] ?? s['description'] ?? _benefitDetails).toString();
        _department = (s['department'] ?? _department).toString();
        _applicationWindow = (s['applicationWindow'] ?? _applicationWindow).toString();
        _isSaved = s['isSaved'] == true;
        _hasApplied = s['hasApplied'] == true;

        final elig = (s['eligibilityCriteria'] as List<dynamic>?) ?? [];
        if (elig.isNotEmpty) {
          _eligibilityCriteria = elig.map((e) => e.toString()).toList();
        }
        final docs = (s['requiredDocuments'] as List<dynamic>?) ?? [];
        if (docs.isNotEmpty) {
          _requiredDocuments = docs.map((d) {
            final map = d as Map<String, dynamic>;
            return (
              icon: Icons.description_outlined,
              label: (map['label'] ?? 'Document').toString(),
            );
          }).toList();
        }
      });
    } catch (_) {
      // Fallback to default values
    }
  }

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _handleApply(BuildContext context) async {
    if (_loadedId != null) {
      try {
        final res = await ApiService.applyForScheme(_loadedId!);
        if (!mounted) return;
        setState(() => _hasApplied = true);
        _showSnack(
          context,
          (res['message'] as String?) ?? 'Application submitted for $_title',
        );
        return;
      } on ApiException catch (e) {
        if (!mounted) return;
        _showSnack(context, e.message);
        return;
      }
    }
    setState(() => _hasApplied = true);
    _showSnack(context, 'Application started for $_title');
  }

  Future<void> _toggleSave(BuildContext context) async {
    if (_loadedId != null) {
      try {
        final res = await ApiService.toggleSaveScheme(_loadedId!);
        if (!mounted) return;
        setState(() => _isSaved = res['isSaved'] == true);
        _showSnack(
          context,
          (res['message'] as String?) ??
              (_isSaved ? 'Saved $_title for later' : 'Removed from saved'),
        );
        return;
      } on ApiException catch (e) {
        if (!mounted) return;
        _showSnack(context, e.message);
        return;
      }
    }
    setState(() => _isSaved = !_isSaved);
    _showSnack(
      context,
      _isSaved ? 'Saved $_title for later' : 'Removed from saved scholarships',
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
                                _buildOverviewCard(),
                                const SizedBox(height: 14),
                                _buildEligibilityCard(),
                                const SizedBox(height: 14),
                                _buildRequiredDocumentsCard(context),
                                const SizedBox(height: 16),
                                _buildApplyButton(context),
                                const SizedBox(height: 10),
                                _buildSaveButton(context),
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
                      'Education & Welfare',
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
              fontSize: 23,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _subtitle,
            style: const TextStyle(
              color: Color(0xFFCDE1EE),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewCard() {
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
          _InfoDetailRow(
            icon: Icons.payments_outlined,
            label: 'Financial benefit',
            value: _benefitDetails,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 11),
            child: Divider(height: 1, color: _borderColor),
          ),
          _InfoDetailRow(
            icon: Icons.account_balance_outlined,
            label: 'Issuing department',
            value: _department,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 11),
            child: Divider(height: 1, color: _borderColor),
          ),
          _InfoDetailRow(
            icon: Icons.calendar_today_outlined,
            label: 'Application window',
            value: _applicationWindow,
          ),
        ],
      ),
    );
  }

  Widget _buildEligibilityCard() {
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
            'Eligibility criteria',
            style: TextStyle(
              color: _textPrimary,
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          ...List.generate(_eligibilityCriteria.length, (index) {
            final item = _eligibilityCriteria[index];
            return Padding(
              padding: EdgeInsets.only(
                bottom: index == _eligibilityCriteria.length - 1 ? 0 : 9,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 1.5),
                    child: Icon(
                      Icons.check_circle_outline_rounded,
                      size: 16,
                      color: _deepTeal,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(
                        color: Color(0xFF4B5563),
                        fontSize: 12.5,
                        height: 1.4,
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

  Widget _buildRequiredDocumentsCard(BuildContext context) {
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
            'Required documents',
            style: TextStyle(
              color: _textPrimary,
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 11),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _requiredDocuments.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 3.4,
            ),
            itemBuilder: (context, index) {
              final doc = _requiredDocuments[index];
              return InkWell(
                onTap: () => _showSnack(
                  context,
                  'Document requirement: ${doc.label}',
                ),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: _docChipBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE1E6F0)),
                  ),
                  child: Row(
                    children: [
                      Icon(doc.icon, size: 15, color: _deepTeal),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          doc.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _textPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildApplyButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: ElevatedButton.icon(
        onPressed: () => _handleApply(context),
        icon: Icon(
          _hasApplied ? Icons.check_circle_outline : Icons.edit_note_rounded,
          size: 19,
        ),
        label: Text(
          _hasApplied ? 'Application in progress' : 'Apply for scholarship',
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor:
              _hasApplied ? const Color(0xFF156D43) : _deepTeal,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
    );
  }

  Widget _buildSaveButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 44,
      child: OutlinedButton.icon(
        onPressed: () => _toggleSave(context),
        icon: Icon(
          _isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          size: 17,
        ),
        label: Text(
          _isSaved ? 'Saved for later' : 'Save for later',
          style: const TextStyle(
            fontSize: 13,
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

class _InfoDetailRow extends StatelessWidget {
  const _InfoDetailRow({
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
                  fontSize: 11.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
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
    );
  }
}
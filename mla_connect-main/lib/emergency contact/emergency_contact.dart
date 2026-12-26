import 'package:flutter/material.dart';
import 'package:mla_connect_/navigation/main_shell.dart';
import 'package:mla_connect_/services/api_service.dart';


class HelplineItem {
  const HelplineItem({
    required this.title,
    required this.subtitle,
    required this.phoneNumber,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final String phoneNumber;
  final IconData icon;
}

class EmergencyContactsPage extends StatefulWidget {
  const EmergencyContactsPage({super.key});

  @override
  State<EmergencyContactsPage> createState() => _EmergencyContactsPageState();
}

class _EmergencyContactsPageState extends State<EmergencyContactsPage> {
  static const Color _deepTeal = Color(0xFF064E78);
  static const Color _deepTealDark = Color(0xFF043D5E);
  static const Color _pageBg = Color(0xFFF6F7FA);
  static const Color _cardBg = Colors.white;
  static const Color _borderColor = Color(0xFFE4E8EF);
  static const Color _textPrimary = Color(0xFF1F2937);
  static const Color _textSecondary = Color(0xFF6B7280);
  static const Color _sosRed = Color(0xFFC61D1D);
  static const Color _sosCardBg = Color(0xFFFCE8E8);
  static const Color _sosCardBorder = Color(0xFFF4B6B6);
  static const Color _iconTileBg = Color(0xFFE3E2FC);

  List<HelplineItem> _helplines = [
    const HelplineItem(
      title: 'Police Control Room',
      subtitle: '100 \u2022 24x7',
      phoneNumber: '100',
      icon: Icons.security_outlined,
    ),
    const HelplineItem(
      title: 'Fire & Rescue',
      subtitle: '101 \u2022 24x7',
      phoneNumber: '101',
      icon: Icons.local_fire_department_outlined,
    ),
    const HelplineItem(
      title: 'Ambulance & Medical',
      subtitle: '108 \u2022 24x7',
      phoneNumber: '108',
      icon: Icons.medical_services_outlined,
    ),
    const HelplineItem(
      title: 'Water & Drain Control',
      subtitle: '1916 \u2022 Municipal',
      phoneNumber: '1916',
      icon: Icons.water_drop_outlined,
    ),
    const HelplineItem(
      title: 'Ward 12 Disaster Desk',
      subtitle: '020-2550-1100',
      phoneNumber: '020-2550-1100',
      icon: Icons.support_agent_outlined,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  IconData _iconFor(String name) {
    switch (name) {
      case 'security':
        return Icons.security_outlined;
      case 'local_fire_department':
        return Icons.local_fire_department_outlined;
      case 'medical_services':
        return Icons.medical_services_outlined;
      case 'water_drop':
        return Icons.water_drop_outlined;
      case 'shield':
        return Icons.shield_outlined;
      default:
        return Icons.support_agent_outlined;
    }
  }

  Future<void> _loadContacts() async {
    try {
      final res = await ApiService.getEmergencyContacts();
      final list = (res['helplines'] as List<dynamic>?) ?? [];
      if (!mounted || list.isEmpty) return;
      setState(() {
        _helplines = list.map((raw) {
          final c = raw as Map<String, dynamic>;
          return HelplineItem(
            title: (c['title'] ?? '').toString(),
            subtitle: (c['subtitle'] ?? '').toString(),
            phoneNumber: (c['phoneNumber'] ?? '').toString(),
            icon: _iconFor((c['icon'] ?? '').toString()),
          );
        }).toList();
      });
    } catch (_) {
      // Keep fallback helplines
    }
  }

  void _triggerCall(BuildContext context, String label, String number) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Dialling $label ($number)...'),
        behavior: SnackBarBehavior.floating,
      ),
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildSosBannerCard(context),
                                const SizedBox(height: 20),
                                const Text(
                                  'Essential helplines',
                                  style: TextStyle(
                                    color: _textPrimary,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ...List.generate(_helplines.length, (index) {
                                  final item = _helplines[index];
                                  return Padding(
                                    padding: EdgeInsets.only(
                                      bottom: index == _helplines.length - 1
                                          ? 0
                                          : 10,
                                    ),
                                    child: _buildHelplineCard(context, item),
                                  );
                                }),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const AppBottomNavBar(selectedIndex: AppNavigation.menuTab),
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
                      'Ward 12 \u2022 Rapid Response',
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
                  color: _sosRed,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.emergency_rounded,
                      color: Colors.white,
                      size: 12.5,
                    ),
                    SizedBox(width: 4),
                    Text(
                      '24x7',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Emergency contacts',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'One-tap access to national emergency lines and Ward 12 civic control rooms.',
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

  Widget _buildSosBannerCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _sosCardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _sosCardBorder),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: _sosRed,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Text(
                  'SOS',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Unified Emergency Helpline',
                      style: TextStyle(
                        color: _sosRed,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Call 112 immediately for police, fire, or medical emergencies anywhere in your ward.',
                      style: TextStyle(
                        color: Color(0xFF4B5563),
                        fontSize: 12,
                        height: 1.42,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              onPressed: () =>
                  _triggerCall(context, 'Unified Emergency Helpline', '112'),
              icon: const Icon(Icons.call_rounded, size: 17),
              label: const Text(
                'Call 112 now',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _sosRed,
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

  Widget _buildHelplineCard(BuildContext context, HelplineItem item) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: _iconTileBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(item.icon, color: _deepTeal, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    color: _textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.subtitle,
                  style: const TextStyle(
                    color: _textSecondary,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: () => _triggerCall(context, item.title, item.phoneNumber),
            borderRadius: BorderRadius.circular(999),
            child: Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: _deepTeal,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.call_rounded,
                color: Colors.white,
                size: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

}
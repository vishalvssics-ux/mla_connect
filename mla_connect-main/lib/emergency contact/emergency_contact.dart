import 'package:flutter/material.dart';
import 'package:mla_connect_/navigation/main_shell.dart';
import 'package:mla_connect_/providers/mla_provider.dart';
import 'package:mla_connect_/widgets/app_page_header.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';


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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MlaProvider>().fetchEmergencyContacts();
    });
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

  List<HelplineItem> get _helplines {
    final list = context.watch<MlaProvider>().emergencyContacts;
    return list.map((c) {
      return HelplineItem(
        title: (c['title'] ?? '').toString(),
        subtitle: (c['subtitle'] ?? '').toString(),
        phoneNumber: (c['phoneNumber'] ?? '').toString(),
        icon: _iconFor((c['icon'] ?? '').toString()),
      );
    }).toList();
  }

  Future<void> _triggerCall(
    BuildContext context,
    String label,
    String number,
  ) async {
    final cleanNumber = number.replaceAll(RegExp(r'[^0-9+]'), '');
    final uri = Uri(scheme: 'tel', path: cleanNumber);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Unable to open dialer for $label ($number)'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Dialling $label ($number)...'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DashboardTopBar(
          showBack: true,
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5.5),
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
                  size: 13,
                ),
                SizedBox(width: 4),
                Text(
                  '24x7',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
        const DashboardBannerCard(
          title: 'Emergency contacts',
          subtitle:
              'One-tap access to national emergency lines and civic control rooms.',
          icon: Icons.emergency_outlined,
        ),
      ],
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
                    fontSize: 13.5,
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
                        fontSize: 13.5,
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
                  fontSize: 14.5,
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
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.subtitle,
                  style: const TextStyle(
                    color: _textSecondary,
                    fontSize: 13,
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
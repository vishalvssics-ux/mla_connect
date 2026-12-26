import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mla_connect_/services/api_client.dart';
import 'package:mla_connect_/services/api_service.dart';



enum ActivityType {
  drugDealing('Drug dealing'),
  suspiciousGathering('Suspicious gathering'),
  supplyStorage('Supply / storage'),
  nearSchoolOrPark('Near school / park');

  const ActivityType(this.label);
  final String label;
}

class ToofanAlertPage extends StatefulWidget {
  const ToofanAlertPage({super.key});

  @override
  State<ToofanAlertPage> createState() => _ToofanAlertPageState();
}

class _ToofanAlertPageState extends State<ToofanAlertPage> {
  static const Color _deepTeal = Color(0xFF064E78);
  static const Color _deepTealDark = Color(0xFF043D5E);
  static const Color _pageBg = Color(0xFFF6F7FA);
  static const Color _cardBg = Colors.white;
  static const Color _borderColor = Color(0xFFE4E8EF);
  static const Color _textPrimary = Color(0xFF1F2937);
  static const Color _textSecondary = Color(0xFF6B7280);
  static const Color _lavenderBannerBg = Color(0xFFE2E0FB);
  static const Color _lavenderBadgeBg = Color(0xFFE3E0FC);
  static const Color _lavenderBadgeText = Color(0xFF5D4EA8);
  static const Color _fieldFill = Color(0xFFF4F6FA);

  final TextEditingController _localityController = TextEditingController(
    text: 'Behind Gandhi Chowk Bus Stand, Ward 12',
  );
  final TextEditingController _timeObservedController = TextEditingController(
    text: '9:30 PM \u2013 11:00 PM (daily)',
  );
  final TextEditingController _observationController = TextEditingController(
    text: 'Frequent late-night exchanges near the closed kiosk behind the park gate.',
  );

  ActivityType _selectedActivity = ActivityType.drugDealing;
  bool _keepAnonymous = true;
  bool _isSending = false;
  XFile? _attachedMedia;
  String? _attachedMediaName;
  int _selectedNavIndex = 1; // Complaints tab active

  @override
  void dispose() {
    _localityController.dispose();
    _timeObservedController.dispose();
    _observationController.dispose();
    super.dispose();
  }

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _handleAttachMedia(BuildContext context) async {
    if (_attachedMedia != null) {
      setState(() {
        _attachedMedia = null;
        _attachedMediaName = null;
      });
      _showSnack(context, 'Removed attachment');
      return;
    }
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (picked != null && mounted) {
        setState(() {
          _attachedMedia = picked;
          _attachedMediaName = picked.name;
        });
        _showSnack(context, 'Attached ${picked.name}');
      }
    } catch (_) {
      _showSnack(context, 'Unable to select media');
    }
  }

  Future<void> _handleSendAlert(BuildContext context) async {
    final locality = _localityController.text.trim();
    final timeObserved = _timeObservedController.text.trim();
    final observation = _observationController.text.trim();

    if (locality.isEmpty || timeObserved.isEmpty || observation.isEmpty) {
      _showSnack(context, 'Please fill locality, time observed, and details');
      return;
    }

    setState(() => _isSending = true);
    try {
      final res = await ApiService.submitToofanAlert(
        activityType: _selectedActivity.label,
        locality: locality,
        timeObserved: timeObserved,
        observation: observation,
        isAnonymous: _keepAnonymous,
        media: _attachedMedia,
      );
      if (!mounted) return;
      final alertId = (res['alert'] as Map<String, dynamic>?)?['alertId'];
      _showSnack(
        context,
        alertId != null
            ? '${res['message']} ($alertId)'
            : (res['message'] as String?) ?? 'Confidential alert sent',
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      _showSnack(context, e.message);
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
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
                                _buildPrivacyBanner(),
                                const SizedBox(height: 14),
                                _buildActivityTypeCard(),
                                const SizedBox(height: 14),
                                _buildReportDetailsCard(context),
                                const SizedBox(height: 16),
                                _buildSendAlertButton(context),
                                const SizedBox(height: 10),
                                _buildHelplineButton(context),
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
                      'Ward 12 \u2022 Anti-Drug Cell',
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
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _lavenderBadgeBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.lock_outline_rounded,
                      color: _lavenderBadgeText,
                      size: 12.5,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Confidential',
                      style: TextStyle(
                        color: _lavenderBadgeText,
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
            'Toofan alert',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Report drug dealing or suspicious activity in your locality directly to your MLA.',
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

  Widget _buildPrivacyBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _lavenderBannerBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD4D0F8)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.verified_user_outlined,
              size: 18,
              color: _deepTeal,
            ),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your identity stays protected',
                  style: TextStyle(
                    color: _textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Reports go directly to MLA Vikramaditya Deshpande\u2019s Anti-Drug Task Desk & Ward Police.',
                  style: TextStyle(
                    color: Color(0xFF4B5563),
                    fontSize: 11.5,
                    height: 1.38,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityTypeCard() {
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
            'Type of activity',
            style: TextStyle(
              color: _textPrimary,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ActivityType.values.map((type) {
              final isSelected = _selectedActivity == type;
              return InkWell(
                onTap: () => setState(() => _selectedActivity = type),
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 7.5,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? _deepTeal : _fieldFill,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: isSelected
                          ? _deepTeal
                          : const Color(0xFFDCE2EC),
                    ),
                  ),
                  child: Text(
                    type.label,
                    style: TextStyle(
                      color: isSelected ? Colors.white : const Color(0xFF4B5563),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildReportDetailsCard(BuildContext context) {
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
            'Locality or exact spot',
            style: TextStyle(
              color: _textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          _buildInputBox(
            controller: _localityController,
            prefixIcon: Icons.location_on_outlined,
          ),
          const SizedBox(height: 13),
          const Text(
            'Usual time observed',
            style: TextStyle(
              color: _textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          _buildInputBox(
            controller: _timeObservedController,
            prefixIcon: Icons.schedule_outlined,
          ),
          const SizedBox(height: 13),
          const Text(
            'What did you observe?',
            style: TextStyle(
              color: _textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          Container(
            decoration: BoxDecoration(
              color: _fieldFill,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFDCE2EC)),
            ),
            child: TextField(
              controller: _observationController,
              maxLines: 3,
              style: const TextStyle(
                color: _textPrimary,
                fontSize: 12,
                height: 1.4,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(12),
              ),
            ),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: () => _handleAttachMedia(context),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              decoration: BoxDecoration(
                color: _fieldFill,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFDCE2EC)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 18,
                    color: _deepTeal,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      _attachedMediaName ?? 'Attach photo or video (optional)',
                      style: const TextStyle(
                        color: _textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: _textSecondary,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          InkWell(
            onTap: () => setState(() => _keepAnonymous = !_keepAnonymous),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 18,
                    height: 18,
                    margin: const EdgeInsets.only(top: 1),
                    decoration: BoxDecoration(
                      color: _keepAnonymous ? _deepTeal : Colors.white,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: _keepAnonymous
                            ? _deepTeal
                            : const Color(0xFF9CA3AF),
                      ),
                    ),
                    child: _keepAnonymous
                        ? const Icon(
                            Icons.check_rounded,
                            size: 13,
                            color: Colors.white,
                          )
                        : null,
                  ),
                  const SizedBox(width: 9),
                  const Expanded(
                    child: Text(
                      'Keep my report anonymous (do not share my name or mobile number)',
                      style: TextStyle(
                        color: _textPrimary,
                        fontSize: 11.5,
                        height: 1.38,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputBox({
    required TextEditingController controller,
    required IconData prefixIcon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _fieldFill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDCE2EC)),
      ),
      child: TextField(
        controller: controller,
        style: const TextStyle(
          color: _textPrimary,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          prefixIcon: Icon(prefixIcon, size: 17, color: _textSecondary),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 11,
          ),
        ),
      ),
    );
  }

  Widget _buildSendAlertButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: ElevatedButton.icon(
        onPressed: _isSending ? null : () => _handleSendAlert(context),
        icon: const Icon(Icons.send_outlined, size: 17),
        label: Text(
          _isSending ? 'Sending alert...' : 'Send confidential alert to MLA',
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: _deepTeal,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
    );
  }

  Widget _buildHelplineButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 44,
      child: OutlinedButton.icon(
        onPressed: () =>
            _showSnack(context, 'Dialling Anti-Drug Helpline 1933...'),
        icon: const Icon(Icons.phone_outlined, size: 17),
        label: const Text(
          'Call Anti-Drug Helpline 1933',
          style: TextStyle(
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
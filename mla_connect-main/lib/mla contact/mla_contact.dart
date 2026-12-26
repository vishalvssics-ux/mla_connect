import 'package:flutter/material.dart';
import 'package:mla_connect_/event%20&%20date/event_date.dart';
import 'package:mla_connect_/navigation/main_shell.dart';
import 'package:mla_connect_/services/api_client.dart';
import 'package:mla_connect_/services/api_service.dart';



enum MlaInquiryTopic {
  appointment('Appointment'),
  developmentWork('Development work'),
  urgentEscalation('Urgent escalation');

  const MlaInquiryTopic(this.label);
  final String label;
}

class ContactMlaOfficePage extends StatefulWidget {
  const ContactMlaOfficePage({super.key});

  @override
  State<ContactMlaOfficePage> createState() => _ContactMlaOfficePageState();
}

class _ContactMlaOfficePageState extends State<ContactMlaOfficePage> {
  static const Color _deepTeal = Color(0xFF064E78);
  static const Color _deepTealDark = Color(0xFF043D5E);
  static const Color _badgeTeal = Color(0xFF0D6291);
  static const Color _pageBg = Color(0xFFF6F7FA);
  static const Color _cardBg = Colors.white;
  static const Color _borderColor = Color(0xFFE4E8EF);
  static const Color _textPrimary = Color(0xFF1F2937);
  static const Color _textSecondary = Color(0xFF6B7280);
  static const Color _mlaBannerBg = Color(0xFFE2E0FB);
  static const Color _fieldFill = Color(0xFFF4F6FA);

  final TextEditingController _subjectController = TextEditingController(
    text: 'Request for Ward 12 streetlight inspection',
  );
  final TextEditingController _messageController = TextEditingController(
    text:
        'Respected Sir, requesting a 10-minute slot regarding pending LED pole installation near Gandhi Chowk.',
  );

  MlaInquiryTopic _selectedTopic = MlaInquiryTopic.appointment;
  bool _isSending = false;

  String _mlaName = 'Vikramaditya Deshpande';
  String _initials = 'VD';
  String _constituency = 'Central Constituency';
  String _deskTitle = 'Public Grievance & Development Desk';
  String _helpline = '+91 20 2553 8410';
  String _officeEmail = 'mla.central@nagarseva.gov.in';
  String _officeAddress =
      'Constituency Bhavan, 14 MG Road, Shivaji Nagar, Pune 411005';
  String _visitingHours =
      'Mon \u2013 Sat \u2022 10:00 AM \u2013 2:00 PM & 4:00 PM \u2013 6:30 PM';

  @override
  void initState() {
    super.initState();
    _loadOffice();
  }

  Future<void> _loadOffice() async {
    try {
      final res = await ApiService.getMlaOffice();
      final office = res['office'] as Map<String, dynamic>?;
      if (!mounted || office == null) return;
      setState(() {
        _mlaName = (office['mlaName'] ?? _mlaName).toString();
        _initials = (office['initials'] ?? _initials).toString();
        _constituency = (office['constituency'] ?? _constituency).toString();
        _deskTitle = (office['deskTitle'] ?? _deskTitle).toString();
        _helpline = (office['helpline'] ?? _helpline).toString();
        _officeEmail = (office['email'] ?? _officeEmail).toString();
        _officeAddress = (office['address'] ?? _officeAddress).toString();
        _visitingHours = (office['visitingHours'] ?? _visitingHours).toString();
      });
    } catch (_) {
      // Keep fallback office info
    }
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _handleSendMessage(BuildContext context) async {
    final subject = _subjectController.text.trim();
    final message = _messageController.text.trim();
    if (subject.isEmpty || message.isEmpty) {
      _showSnack(context, 'Please enter both subject and message');
      return;
    }

    setState(() => _isSending = true);
    try {
      final res = await ApiService.sendMlaMessage(
        topic: _selectedTopic.label,
        subject: subject,
        message: message,
      );
      if (!mounted) return;
      final ref = (res['mlaMessage'] as Map<String, dynamic>?)?['referenceId'];
      _showSnack(
        context,
        ref != null
            ? '${_selectedTopic.label} request sent (Ref: $ref)'
            : (res['message'] as String?) ?? 'Request sent to MLA office',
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
                                _buildMlaBanner(),
                                const SizedBox(height: 14),
                                _buildOfficeDetailsCard(context),
                                const SizedBox(height: 14),
                                _buildMessageFormCard(context),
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
                      'Central Constituency \u2022 Ward 12',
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
                      Icons.schedule_outlined,
                      color: Color(0xFF9CD3F5),
                      size: 12.5,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'Mon\u2013Sat',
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
            'Contact MLA office',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Reach your constituency desk for appointments, letters, or urgent civic escalations.',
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

  Widget _buildMlaBanner() {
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
            child: Text(
              _initials,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _mlaName,
                  style: const TextStyle(
                    color: _textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'MLA \u2022 $_constituency',
                  style: const TextStyle(
                    color: _textSecondary,
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _deskTitle,
                  style: const TextStyle(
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

  Widget _buildOfficeDetailsCard(BuildContext context) {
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.phone_outlined,
                  size: 18,
                  color: _deepTeal,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Office helpline',
                      style: TextStyle(
                        color: _textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _helpline,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        color: _textPrimary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 29,
                child: ElevatedButton(
                  onPressed: () => _showSnack(
                    context,
                    'Dialling MLA Office helpline ($_helpline)...',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _deepTeal,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  child: const Text(
                    'Call',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 11),
            child: Divider(height: 1, color: _borderColor),
          ),
          _OfficeInfoRow(
            icon: Icons.mail_outline_rounded,
            label: 'Official email',
            value: _officeEmail,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 11),
            child: Divider(height: 1, color: _borderColor),
          ),
          _OfficeInfoRow(
            icon: Icons.location_on_outlined,
            label: 'Constituency office',
            value: _officeAddress,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 11),
            child: Divider(height: 1, color: _borderColor),
          ),
          _OfficeInfoRow(
            icon: Icons.schedule_outlined,
            label: 'Visiting hours',
            value: _visitingHours,
          ),
        ],
      ),
    );
  }

  Widget _buildMessageFormCard(BuildContext context) {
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
            'Send a message',
            style: TextStyle(
              color: _textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: MlaInquiryTopic.values.map((topic) {
              final isSelected = _selectedTopic == topic;
              return InkWell(
                onTap: () => setState(() => _selectedTopic = topic),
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
                      color:
                          isSelected ? _deepTeal : const Color(0xFFDCE2EC),
                    ),
                  ),
                  child: Text(
                    topic.label,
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
          const SizedBox(height: 14),
          const Text(
            'Subject',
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
              controller: _subjectController,
              style: const TextStyle(
                color: _textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
              ),
            ),
          ),
          const SizedBox(height: 13),
          const Text(
            'Message',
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
              controller: _messageController,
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
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              onPressed: _isSending ? null : () => _handleSendMessage(context),
              icon: const Icon(Icons.send_outlined, size: 17),
              label: Text(
                _isSending ? 'Sending...' : 'Send to MLA office',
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
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const EventDateTimePage(),
                ),
              ),
              icon: const Icon(Icons.event_available_outlined, size: 17),
              label: const Text(
                'Book in-person visit',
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
          ),
        ],
      ),
    );
  }
}

class _OfficeInfoRow extends StatelessWidget {
  const _OfficeInfoRow({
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
            size: 18,
            color: _deepTeal,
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
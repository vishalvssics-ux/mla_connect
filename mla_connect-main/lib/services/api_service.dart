import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mla_connect_/services/api_client.dart';

class ApiService {
  ApiService._();

  static final ApiClient _client = ApiClient.instance;

  static String _currentPlatform() {
    if (kIsWeb) return 'web';
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'android';
      case TargetPlatform.iOS:
        return 'ios';
      case TargetPlatform.windows:
        return 'windows';
      case TargetPlatform.macOS:
        return 'macos';
      default:
        return 'unknown';
    }
  }

  // ---------------- AUTH ----------------

  static Future<Map<String, dynamic>> register({
    required String fullName,
    required String mobile,
    required String email,
    required String ward,
    required String password,
    bool acceptedTerms = true,
  }) async {
    final res = await _client.post('/api/auth/register', body: {
      'fullName': fullName,
      'mobile': mobile,
      'email': email,
      'ward': ward,
      'password': password,
      'acceptedTerms': acceptedTerms,
      'platform': _currentPlatform(),
    });
    if (res['token'] != null) {
      await _client.saveAuth(
        token: res['token'] as String,
        sessionId: res['sessionId']?.toString(),
        user: res['user'] as Map<String, dynamic>?,
      );
    }
    return res;
  }

  static Future<Map<String, dynamic>> login({
    required String identifier,
    required String password,
  }) async {
    final res = await _client.post('/api/auth/login', body: {
      'identifier': identifier,
      'password': password,
      'platform': _currentPlatform(),
    });
    if (res['token'] != null) {
      await _client.saveAuth(
        token: res['token'] as String,
        sessionId: res['sessionId']?.toString(),
        user: res['user'] as Map<String, dynamic>?,
      );
    }
    return res;
  }

  static Future<Map<String, dynamic>> sendOtp({
    required String contact,
    String channel = 'sms',
    String purpose = 'login',
  }) {
    return _client.post('/api/auth/otp/send', body: {
      'contact': contact,
      'channel': channel,
      'purpose': purpose,
    });
  }

  static Future<Map<String, dynamic>> verifyOtp({
    required String contact,
    required String code,
    String channel = 'sms',
    String purpose = 'login',
  }) async {
    final res = await _client.post('/api/auth/otp/verify', body: {
      'contact': contact,
      'code': code,
      'channel': channel,
      'purpose': purpose,
      'platform': _currentPlatform(),
    });
    if (res['token'] != null) {
      await _client.saveAuth(
        token: res['token'] as String,
        sessionId: res['sessionId']?.toString(),
        user: res['user'] as Map<String, dynamic>?,
      );
    }
    return res;
  }

  static Future<Map<String, dynamic>> resetPassword({
    required String contact,
    required String code,
    required String newPassword,
    String channel = 'sms',
  }) {
    return _client.post('/api/auth/forgot-password/reset', body: {
      'contact': contact,
      'channel': channel,
      'code': code,
      'newPassword': newPassword,
    });
  }

  static Future<Map<String, dynamic>> verifyPasskey({String? identifier}) async {
    final res = await _client.post('/api/auth/passkey/verify', body: {
      if (identifier != null && identifier.isNotEmpty) 'identifier': identifier,
      'platform': _currentPlatform(),
    });
    if (res['token'] != null) {
      await _client.saveAuth(
        token: res['token'] as String,
        sessionId: res['sessionId']?.toString(),
        user: res['user'] as Map<String, dynamic>?,
      );
    }
    return res;
  }

  static Future<Map<String, dynamic>> verifyCivicPin(String pin) {
    return _client.post('/api/auth/pin/verify', body: {'pin': pin});
  }

  static Future<Map<String, dynamic>> setCivicPin(String pin) {
    return _client.post('/api/auth/pin/set', body: {'pin': pin});
  }

  static Future<Map<String, dynamic>> getSessions() {
    return _client.get('/api/auth/sessions');
  }

  static Future<Map<String, dynamic>> revokeSession(String sessionId) {
    return _client.delete('/api/auth/sessions/$sessionId');
  }

  static Future<Map<String, dynamic>> signOutOtherDevices() {
    return _client.delete('/api/auth/sessions/others/all');
  }

  static Future<void> logout({bool signOutAllDevices = false}) async {
    try {
      if (_client.isLoggedIn) {
        await _client.post('/api/auth/logout', body: {
          'signOutAllDevices': signOutAllDevices,
        });
      }
    } finally {
      await _client.clearAuth();
    }
  }

  // ---------------- USERS & DASHBOARD ----------------

  static Future<Map<String, dynamic>> getProfile() async {
    final res = await _client.get('/api/users/profile');
    if (res['user'] is Map<String, dynamic>) {
      await _client.updateCachedUser(res['user'] as Map<String, dynamic>);
    }
    return res;
  }

  static Future<Map<String, dynamic>> updateProfile(
    Map<String, dynamic> updates,
  ) async {
    final res = await _client.put('/api/users/profile', body: updates);
    if (res['user'] is Map<String, dynamic>) {
      await _client.updateCachedUser(res['user'] as Map<String, dynamic>);
    }
    return res;
  }

  static Future<Map<String, dynamic>> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return _client.put('/api/users/password', body: {
      'currentPassword': currentPassword,
      'newPassword': newPassword,
    });
  }

  static Future<Map<String, dynamic>> getDashboardSummary() {
    return _client.get('/api/users/dashboard');
  }

  // ---------------- COMPLAINTS ----------------

  static Future<Map<String, dynamic>> getComplaints({
    String? status,
    String? category,
    String? search,
    bool mine = false,
  }) {
    return _client.get('/api/complaints', query: {
      'status': status,
      'category': category,
      'search': search,
      if (mine) 'mine': 'true',
    });
  }

  static Future<Map<String, dynamic>> getComplaintById(String id) {
    return _client.get('/api/complaints/$id');
  }

  static Future<Map<String, dynamic>> createComplaint({
    required String type,
    required String category,
    required String title,
    required String description,
    required String location,
    String priority = 'Medium',
    String language = 'English',
    int durationSeconds = 0,
    String transcript = '',
    List<XFile> photos = const [],
  }) {
    if (photos.isNotEmpty) {
      return _client.postMultipart(
        '/api/complaints',
        fields: {
          'type': type,
          'category': category,
          'title': title,
          'description': description,
          'location': location,
          'priority': priority,
          'language': language,
          'durationSeconds': durationSeconds.toString(),
          'transcript': transcript,
        },
        fileField: 'photos',
        files: photos,
      );
    }

    return _client.post('/api/complaints', body: {
      'type': type,
      'category': category,
      'title': title,
      'description': description,
      'location': location,
      'priority': priority,
      'language': language,
      'durationSeconds': durationSeconds,
      'transcript': transcript,
    });
  }

  static Future<Map<String, dynamic>> addComplaintFollowUp(
    String complaintId,
    String note,
  ) {
    return _client.post('/api/complaints/$complaintId/follow-up', body: {
      'note': note,
    });
  }

  static Future<Map<String, dynamic>> escalateComplaint(String complaintId) {
    return _client.patch('/api/complaints/$complaintId/escalate');
  }

  // ---------------- ANNOUNCEMENTS ----------------

  static Future<Map<String, dynamic>> getAnnouncements({String? category}) {
    return _client.get('/api/announcements', query: {'category': category});
  }

  // ---------------- EVENTS ----------------

  static Future<Map<String, dynamic>> getEvents({String? category}) {
    return _client.get('/api/events', query: {'category': category});
  }

  static Future<Map<String, dynamic>> getEventCalendar({
    int year = 2026,
    int month = 12,
  }) {
    return _client.get('/api/events/calendar', query: {
      'year': year.toString(),
      'month': month.toString(),
    });
  }

  static Future<Map<String, dynamic>> getEventById(String id) {
    return _client.get('/api/events/$id');
  }

  static Future<Map<String, dynamic>> toggleEventRsvp(String eventId) {
    return _client.post('/api/events/$eventId/rsvp');
  }

  static Future<Map<String, dynamic>> toggleEventReminder(String eventId) {
    return _client.post('/api/events/$eventId/reminder');
  }

  // ---------------- SCHEMES & SCHOLARSHIPS ----------------

  static Future<Map<String, dynamic>> getSchemes({
    String? kind,
    String? category,
    String? search,
  }) {
    return _client.get('/api/schemes', query: {
      'kind': kind,
      'category': category,
      'search': search,
    });
  }

  static Future<Map<String, dynamic>> getScholarships({
    String? category,
    String? search,
  }) {
    return _client.get('/api/schemes/scholarships', query: {
      'category': category,
      'search': search,
    });
  }

  static Future<Map<String, dynamic>> getSchemeById(String id) {
    return _client.get('/api/schemes/$id');
  }

  static Future<Map<String, dynamic>> applyForScheme(
    String schemeId, {
    String remarks = '',
  }) {
    return _client.post('/api/schemes/$schemeId/apply', body: {
      'remarks': remarks,
    });
  }

  static Future<Map<String, dynamic>> toggleSaveScheme(String schemeId) {
    return _client.post('/api/schemes/$schemeId/save');
  }

  // ---------------- MLA OFFICE & PROGRAMMES ----------------

  static Future<Map<String, dynamic>> getMlaOffice() {
    return _client.get('/api/mla/office');
  }

  static Future<Map<String, dynamic>> sendMlaMessage({
    required String topic,
    required String subject,
    required String message,
  }) {
    return _client.post('/api/mla/messages', body: {
      'topic': topic,
      'subject': subject,
      'message': message,
    });
  }

  static Future<Map<String, dynamic>> getMlaProgrammes({String? category}) {
    return _client.get('/api/mla/programmes', query: {'category': category});
  }

  static Future<Map<String, dynamic>> toggleProgrammeParticipation(
    String programmeId,
  ) {
    return _client.post('/api/mla/programmes/$programmeId/participate');
  }

  // ---------------- TOOFAN ALERTS ----------------

  static Future<Map<String, dynamic>> submitToofanAlert({
    required String activityType,
    required String locality,
    required String timeObserved,
    required String observation,
    required bool isAnonymous,
    XFile? media,
  }) {
    if (media != null) {
      return _client.postMultipart(
        '/api/toofan-alerts',
        fields: {
          'activityType': activityType,
          'locality': locality,
          'timeObserved': timeObserved,
          'observation': observation,
          'isAnonymous': isAnonymous.toString(),
        },
        fileField: 'media',
        files: [media],
      );
    }

    return _client.post('/api/toofan-alerts', body: {
      'activityType': activityType,
      'locality': locality,
      'timeObserved': timeObserved,
      'observation': observation,
      'isAnonymous': isAnonymous,
    });
  }

  // ---------------- EMERGENCY CONTACTS ----------------

  static Future<Map<String, dynamic>> getEmergencyContacts() {
    return _client.get('/api/emergency-contacts');
  }

  // ---------------- NOTIFICATIONS ----------------

  static Future<Map<String, dynamic>> getNotifications({String filter = 'all'}) {
    return _client.get('/api/notifications', query: {'filter': filter});
  }

  static Future<Map<String, dynamic>> markNotificationRead(String id) {
    return _client.patch('/api/notifications/$id/read');
  }

  static Future<Map<String, dynamic>> markAllNotificationsRead() {
    return _client.patch('/api/notifications/read-all');
  }
}

import 'package:flutter/foundation.dart';
import 'package:mla_connect_/services/api_client.dart';
import 'package:mla_connect_/services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider() {
    _user = ApiClient.instance.currentUser;
    ApiClient.instance.currentUserNotifier.addListener(_onUserChanged);
  }

  Map<String, dynamic>? _user;
  bool _isLoading = false;
  bool _isLoadingSessions = false;
  String? _errorMessage;
  List<Map<String, dynamic>> _sessions = [];

  Map<String, dynamic>? get user => _user;
  bool get isLoggedIn => ApiClient.instance.isLoggedIn;
  bool get isLoading => _isLoading;
  bool get isLoadingSessions => _isLoadingSessions;
  String? get errorMessage => _errorMessage;
  List<Map<String, dynamic>> get sessions => _sessions;

  String get fullName => (_user?['fullName'] ?? '').toString().trim();
  String get firstName {
    final name = fullName;
    if (name.isEmpty) return 'Citizen';
    return name.split(RegExp(r'\s+')).first;
  }

  String get ward => (_user?['ward'] ?? '').toString().trim();
  String get mobile => (_user?['mobile'] ?? '').toString().trim();
  String get email => (_user?['email'] ?? '').toString().trim();
  String get citizenId => (_user?['citizenId'] ?? '').toString().trim();
  bool get mobileVerified => _user?['mobileVerified'] == true;
  bool get emailVerified => _user?['emailVerified'] == true;
  bool get passkeyEnabled => _user?['passkeyEnabled'] == true;
  bool get twoFactorSmsEnabled => _user?['twoFactorSmsEnabled'] == true;
  bool get hasCivicPin => _user?['hasCivicPin'] == true;

  void _onUserChanged() {
    _user = ApiClient.instance.currentUserNotifier.value;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> login({
    required String identifier,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await ApiService.login(identifier: identifier, password: password);
      _user = ApiClient.instance.currentUser;
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Failed to sign in. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String fullName,
    required String mobile,
    required String email,
    required String ward,
    required String password,
    bool acceptedTerms = true,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await ApiService.register(
        fullName: fullName,
        mobile: mobile,
        email: email,
        ward: ward,
        password: password,
        acceptedTerms: acceptedTerms,
      );
      _user = ApiClient.instance.currentUser;
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Registration failed. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>?> sendOtp({
    required String contact,
    String channel = 'sms',
    String purpose = 'login',
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      return await ApiService.sendOtp(
        contact: contact,
        channel: channel,
        purpose: purpose,
      );
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (_) {
      _errorMessage = 'Unable to send OTP.';
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> verifyOtp({
    required String contact,
    required String code,
    String channel = 'sms',
    String purpose = 'login',
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await ApiService.verifyOtp(
        contact: contact,
        code: code,
        channel: channel,
        purpose: purpose,
      );
      _user = ApiClient.instance.currentUser;
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'OTP verification failed.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> resetPassword({
    required String contact,
    required String code,
    required String newPassword,
    String channel = 'sms',
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await ApiService.resetPassword(
        contact: contact,
        code: code,
        newPassword: newPassword,
        channel: channel,
      );
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Failed to reset password.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> verifyPasskey({String? identifier}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await ApiService.verifyPasskey(identifier: identifier);
      _user = ApiClient.instance.currentUser;
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Passkey verification failed.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> verifyCivicPin(String pin) async {
    _errorMessage = null;
    try {
      await ApiService.verifyCivicPin(pin);
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'PIN verification failed.';
      return false;
    }
  }

  Future<bool> setCivicPin(String pin) async {
    _errorMessage = null;
    try {
      await ApiService.setCivicPin(pin);
      await fetchProfile();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Failed to update PIN.';
      return false;
    }
  }

  Future<void> fetchProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final res = await ApiService.getProfile();
      if (res['user'] is Map<String, dynamic>) {
        _user = res['user'] as Map<String, dynamic>;
      }
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Unable to load profile.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfile(Map<String, dynamic> updates) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final res = await ApiService.updateProfile(updates);
      if (res['user'] is Map<String, dynamic>) {
        _user = res['user'] as Map<String, dynamic>;
      }
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Failed to update profile.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await ApiService.updatePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Failed to update password.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchSessions() async {
    _isLoadingSessions = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final res = await ApiService.getSessions();
      final list = (res['sessions'] as List<dynamic>?) ?? [];
      _sessions = list.whereType<Map<String, dynamic>>().toList();
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Unable to load active sessions.';
    } finally {
      _isLoadingSessions = false;
      notifyListeners();
    }
  }

  Future<bool> revokeSession(String sessionId) async {
    _errorMessage = null;
    try {
      await ApiService.revokeSession(sessionId);
      _sessions.removeWhere((s) => s['_id']?.toString() == sessionId);
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'Failed to sign out device.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> signOutOtherDevices() async {
    _errorMessage = null;
    try {
      await ApiService.signOutOtherDevices();
      await fetchSessions();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'Failed to sign out other devices.';
      notifyListeners();
      return false;
    }
  }

  Future<void> logout({bool signOutAllDevices = false}) async {
    _isLoading = true;
    notifyListeners();
    try {
      await ApiService.logout(signOutAllDevices: signOutAllDevices);
      _user = null;
      _sessions = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    ApiClient.instance.currentUserNotifier.removeListener(_onUserChanged);
    super.dispose();
  }
}

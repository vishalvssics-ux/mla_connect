import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mla_connect_/services/api_client.dart';
import 'package:mla_connect_/services/api_service.dart';

class MlaProvider extends ChangeNotifier {
  Map<String, dynamic>? _mlaOffice;
  List<Map<String, dynamic>> _programmes = [];
  List<Map<String, dynamic>> _announcements = [];
  List<Map<String, dynamic>> _emergencyContacts = [];

  bool _isLoadingOffice = false;
  bool _isLoadingProgrammes = false;
  bool _isLoadingAnnouncements = false;
  bool _isLoadingContacts = false;
  bool _isSubmitting = false;
  String? _error;

  Map<String, dynamic>? get mlaOffice => _mlaOffice;
  List<Map<String, dynamic>> get programmes => _programmes;
  List<Map<String, dynamic>> get announcements => _announcements;
  List<Map<String, dynamic>> get emergencyContacts => _emergencyContacts;

  bool get isLoadingOffice => _isLoadingOffice;
  bool get isLoadingProgrammes => _isLoadingProgrammes;
  bool get isLoadingAnnouncements => _isLoadingAnnouncements;
  bool get isLoadingContacts => _isLoadingContacts;
  bool get isSubmitting => _isSubmitting;
  String? get error => _error;

  Future<void> fetchMlaOffice() async {
    _isLoadingOffice = true;
    _error = null;
    notifyListeners();
    try {
      final res = await ApiService.getMlaOffice();
      if (res['office'] is Map<String, dynamic>) {
        _mlaOffice = res['office'] as Map<String, dynamic>;
      }
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Unable to load MLA office details.';
    } finally {
      _isLoadingOffice = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>?> sendMlaMessage({
    required String topic,
    required String subject,
    required String message,
  }) async {
    _isSubmitting = true;
    _error = null;
    notifyListeners();
    try {
      return await ApiService.sendMlaMessage(
        topic: topic,
        subject: subject,
        message: message,
      );
    } on ApiException catch (e) {
      _error = e.message;
      return null;
    } catch (_) {
      _error = 'Failed to send message to MLA office.';
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> fetchProgrammes({String? category}) async {
    _isLoadingProgrammes = true;
    _error = null;
    notifyListeners();
    try {
      final res = await ApiService.getMlaProgrammes(category: category);
      final list = (res['programmes'] as List<dynamic>?) ?? [];
      _programmes = list.whereType<Map<String, dynamic>>().toList();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Unable to load MLA programmes.';
    } finally {
      _isLoadingProgrammes = false;
      notifyListeners();
    }
  }

  Future<bool?> toggleProgrammeParticipation(String programmeId) async {
    _error = null;
    try {
      final res = await ApiService.toggleProgrammeParticipation(programmeId);
      final isParticipating = res['isParticipating'] == true;
      _programmes = _programmes.map((p) {
        if (p['_id']?.toString() == programmeId) {
          return {...p, 'isParticipating': isParticipating};
        }
        return p;
      }).toList();
      notifyListeners();
      return isParticipating;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return null;
    } catch (_) {
      _error = 'Unable to update participation.';
      notifyListeners();
      return null;
    }
  }

  Future<void> fetchAnnouncements({String? category}) async {
    _isLoadingAnnouncements = true;
    _error = null;
    notifyListeners();
    try {
      final res = await ApiService.getAnnouncements(category: category);
      final list = (res['announcements'] as List<dynamic>?) ?? [];
      _announcements = list.whereType<Map<String, dynamic>>().toList();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Unable to load announcements.';
    } finally {
      _isLoadingAnnouncements = false;
      notifyListeners();
    }
  }

  Future<void> fetchEmergencyContacts() async {
    _isLoadingContacts = true;
    _error = null;
    notifyListeners();
    try {
      final res = await ApiService.getEmergencyContacts();
      final list =
          (res['helplines'] as List<dynamic>?) ??
          (res['contacts'] as List<dynamic>?) ??
          [];
      _emergencyContacts = list.whereType<Map<String, dynamic>>().toList();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Unable to load emergency contacts.';
    } finally {
      _isLoadingContacts = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>?> submitToofanAlert({
    required String activityType,
    required String locality,
    required String timeObserved,
    required String observation,
    required bool isAnonymous,
    XFile? media,
  }) async {
    _isSubmitting = true;
    _error = null;
    notifyListeners();
    try {
      return await ApiService.submitToofanAlert(
        activityType: activityType,
        locality: locality,
        timeObserved: timeObserved,
        observation: observation,
        isAnonymous: isAnonymous,
        media: media,
      );
    } on ApiException catch (e) {
      _error = e.message;
      return null;
    } catch (_) {
      _error = 'Failed to submit alert.';
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}

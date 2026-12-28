import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mla_connect_/services/api_client.dart';
import 'package:mla_connect_/services/api_service.dart';

class ComplaintProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _complaints = [];
  Map<String, dynamic>? _selectedComplaint;
  bool _isLoading = false;
  bool _isLoadingDetail = false;
  bool _isSubmitting = false;
  String? _error;
  String? _detailError;

  List<Map<String, dynamic>> get complaints => _complaints;
  Map<String, dynamic>? get selectedComplaint => _selectedComplaint;
  bool get isLoading => _isLoading;
  bool get isLoadingDetail => _isLoadingDetail;
  bool get isSubmitting => _isSubmitting;
  String? get error => _error;
  String? get detailError => _detailError;

  Future<void> fetchComplaints({
    String? status,
    String? category,
    String? search,
    bool mine = false,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await ApiService.getComplaints(
        status: status,
        category: category,
        search: search,
        mine: mine,
      );
      final list = (res['complaints'] as List<dynamic>?) ?? [];
      _complaints = list.whereType<Map<String, dynamic>>().toList();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Unable to load complaints.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchComplaintById(String id) async {
    _isLoadingDetail = true;
    _detailError = null;
    notifyListeners();
    try {
      final res = await ApiService.getComplaintById(id);
      if (res['complaint'] is Map<String, dynamic>) {
        _selectedComplaint = res['complaint'] as Map<String, dynamic>;
      }
    } on ApiException catch (e) {
      _detailError = e.message;
    } catch (_) {
      _detailError = 'Unable to load complaint details.';
    } finally {
      _isLoadingDetail = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>?> createComplaint({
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
  }) async {
    _isSubmitting = true;
    _error = null;
    notifyListeners();
    try {
      final res = await ApiService.createComplaint(
        type: type,
        category: category,
        title: title,
        description: description,
        location: location,
        priority: priority,
        language: language,
        durationSeconds: durationSeconds,
        transcript: transcript,
        photos: photos,
      );
      if (res['complaint'] is Map<String, dynamic>) {
        _complaints.insert(0, res['complaint'] as Map<String, dynamic>);
      }
      return res;
    } on ApiException catch (e) {
      _error = e.message;
      return null;
    } catch (_) {
      _error = 'Failed to submit complaint.';
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> addFollowUp(String complaintId, String note) async {
    _detailError = null;
    try {
      final res = await ApiService.addComplaintFollowUp(complaintId, note);
      if (res['complaint'] is Map<String, dynamic>) {
        _selectedComplaint = res['complaint'] as Map<String, dynamic>;
      }
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _detailError = e.message;
      notifyListeners();
      return false;
    } catch (_) {
      _detailError = 'Failed to add follow-up.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> escalateComplaint(String complaintId) async {
    _detailError = null;
    try {
      final res = await ApiService.escalateComplaint(complaintId);
      if (res['complaint'] is Map<String, dynamic>) {
        _selectedComplaint = res['complaint'] as Map<String, dynamic>;
      }
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _detailError = e.message;
      notifyListeners();
      return false;
    } catch (_) {
      _detailError = 'Failed to escalate complaint.';
      notifyListeners();
      return false;
    }
  }
}

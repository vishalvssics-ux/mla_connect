import 'package:flutter/foundation.dart';
import 'package:mla_connect_/services/api_client.dart';
import 'package:mla_connect_/services/api_service.dart';

class SchemeProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _schemes = [];
  List<Map<String, dynamic>> _scholarships = [];
  Map<String, dynamic>? _selectedScheme;

  bool _isLoadingSchemes = false;
  bool _isLoadingScholarships = false;
  bool _isLoadingDetail = false;
  String? _error;

  List<Map<String, dynamic>> get schemes => _schemes;
  List<Map<String, dynamic>> get scholarships => _scholarships;
  Map<String, dynamic>? get selectedScheme => _selectedScheme;
  bool get isLoadingSchemes => _isLoadingSchemes;
  bool get isLoadingScholarships => _isLoadingScholarships;
  bool get isLoadingDetail => _isLoadingDetail;
  String? get error => _error;

  Future<void> fetchSchemes({
    String? kind,
    String? category,
    String? search,
  }) async {
    _isLoadingSchemes = true;
    _error = null;
    notifyListeners();
    try {
      final res = await ApiService.getSchemes(
        kind: kind,
        category: category,
        search: search,
      );
      final list = (res['schemes'] as List<dynamic>?) ?? [];
      _schemes = list.whereType<Map<String, dynamic>>().toList();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Unable to load government schemes.';
    } finally {
      _isLoadingSchemes = false;
      notifyListeners();
    }
  }

  Future<void> fetchScholarships({
    String? category,
    String? search,
  }) async {
    _isLoadingScholarships = true;
    _error = null;
    notifyListeners();
    try {
      final res = await ApiService.getScholarships(
        category: category,
        search: search,
      );
      final list =
          (res['schemes'] as List<dynamic>?) ??
          (res['scholarships'] as List<dynamic>?) ??
          [];
      _scholarships = list.whereType<Map<String, dynamic>>().toList();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Unable to load scholarships.';
    } finally {
      _isLoadingScholarships = false;
      notifyListeners();
    }
  }

  Future<void> fetchSchemeById(String id) async {
    _isLoadingDetail = true;
    _error = null;
    notifyListeners();
    try {
      final res = await ApiService.getSchemeById(id);
      if (res['scheme'] is Map<String, dynamic>) {
        _selectedScheme = res['scheme'] as Map<String, dynamic>;
      }
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Unable to load scheme details.';
    } finally {
      _isLoadingDetail = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>?> applyForScheme(
    String schemeId, {
    String remarks = '',
  }) async {
    _error = null;
    try {
      final res = await ApiService.applyForScheme(schemeId, remarks: remarks);
      await fetchSchemeById(schemeId);
      return res;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return null;
    } catch (_) {
      _error = 'Application failed.';
      notifyListeners();
      return null;
    }
  }

  Future<bool?> toggleSaveScheme(String schemeId) async {
    _error = null;
    try {
      final res = await ApiService.toggleSaveScheme(schemeId);
      final isSaved = res['isSaved'] == true;
      if (_selectedScheme != null &&
          _selectedScheme!['_id']?.toString() == schemeId) {
        _selectedScheme = {
          ..._selectedScheme!,
          'isSaved': isSaved,
        };
      }
      notifyListeners();
      return isSaved;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return null;
    } catch (_) {
      _error = 'Unable to update saved status.';
      notifyListeners();
      return null;
    }
  }
}

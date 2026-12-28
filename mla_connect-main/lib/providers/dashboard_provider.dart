import 'package:flutter/foundation.dart';
import 'package:mla_connect_/services/api_client.dart';
import 'package:mla_connect_/services/api_service.dart';

class DashboardProvider extends ChangeNotifier {
  bool _isLoading = false;
  String? _error;

  int _activeComplaints = 0;
  int _inProgressComplaints = 0;
  int _openSchemes = 0;
  int _openScholarships = 0;
  int _unreadNotifications = 0;

  List<Map<String, dynamic>> _announcements = [];
  List<Map<String, dynamic>> _recentComplaints = [];
  List<Map<String, dynamic>> _upcomingEvents = [];
  List<Map<String, dynamic>> _featuredScholarships = [];

  bool get isLoading => _isLoading;
  String? get error => _error;
  int get activeComplaints => _activeComplaints;
  int get inProgressComplaints => _inProgressComplaints;
  int get openSchemes => _openSchemes;
  int get openScholarships => _openScholarships;
  int get unreadNotifications => _unreadNotifications;
  List<Map<String, dynamic>> get announcements => _announcements;
  List<Map<String, dynamic>> get recentComplaints => _recentComplaints;
  List<Map<String, dynamic>> get upcomingEvents => _upcomingEvents;
  List<Map<String, dynamic>> get featuredScholarships => _featuredScholarships;

  Map<String, dynamic>? get topAnnouncement =>
      _announcements.isNotEmpty ? _announcements.first : null;
  Map<String, dynamic>? get topEvent =>
      _upcomingEvents.isNotEmpty ? _upcomingEvents.first : null;
  Map<String, dynamic>? get topScholarship =>
      _featuredScholarships.isNotEmpty ? _featuredScholarships.first : null;

  Future<void> loadDashboard() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await ApiService.getDashboardSummary();
      final stats = res['stats'] as Map<String, dynamic>?;
      if (stats != null) {
        _activeComplaints = (stats['activeComplaints'] as num?)?.toInt() ?? 0;
        _inProgressComplaints =
            (stats['inProgressComplaints'] as num?)?.toInt() ?? 0;
        _openSchemes = (stats['openSchemes'] as num?)?.toInt() ?? 0;
        _openScholarships = (stats['openScholarships'] as num?)?.toInt() ?? 0;
        _unreadNotifications =
            (stats['unreadNotifications'] as num?)?.toInt() ?? 0;
      }
      _announcements = ((res['announcements'] as List<dynamic>?) ?? [])
          .whereType<Map<String, dynamic>>()
          .toList();
      _recentComplaints = ((res['recentComplaints'] as List<dynamic>?) ?? [])
          .whereType<Map<String, dynamic>>()
          .toList();
      _upcomingEvents = ((res['upcomingEvents'] as List<dynamic>?) ?? [])
          .whereType<Map<String, dynamic>>()
          .toList();
      _featuredScholarships =
          ((res['featuredScholarships'] as List<dynamic>?) ?? [])
              .whereType<Map<String, dynamic>>()
              .toList();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Unable to load dashboard data.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

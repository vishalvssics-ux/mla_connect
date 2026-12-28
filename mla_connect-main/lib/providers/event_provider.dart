import 'package:flutter/foundation.dart';
import 'package:mla_connect_/services/api_client.dart';
import 'package:mla_connect_/services/api_service.dart';

class EventProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _events = [];
  List<Map<String, dynamic>> _calendarEvents = [];
  Map<String, dynamic> _eventsByDay = {};
  Map<String, dynamic>? _selectedEvent;

  bool _isLoading = false;
  bool _isLoadingCalendar = false;
  bool _isLoadingDetail = false;
  String? _error;

  List<Map<String, dynamic>> get events => _events;
  List<Map<String, dynamic>> get calendarEvents => _calendarEvents;
  Map<String, dynamic> get eventsByDay => _eventsByDay;
  Map<String, dynamic>? get selectedEvent => _selectedEvent;
  bool get isLoading => _isLoading;
  bool get isLoadingCalendar => _isLoadingCalendar;
  bool get isLoadingDetail => _isLoadingDetail;
  String? get error => _error;

  Future<void> fetchEvents({String? category}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await ApiService.getEvents(category: category);
      final list = (res['events'] as List<dynamic>?) ?? [];
      _events = list.whereType<Map<String, dynamic>>().toList();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Unable to load upcoming events.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchEventCalendar({int year = 2026, int month = 12}) async {
    _isLoadingCalendar = true;
    _error = null;
    notifyListeners();
    try {
      final res = await ApiService.getEventCalendar(year: year, month: month);
      final list = (res['events'] as List<dynamic>?) ?? [];
      _calendarEvents = list.whereType<Map<String, dynamic>>().toList();
      _eventsByDay = (res['eventsByDay'] as Map<String, dynamic>?) ?? {};
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Unable to load event calendar.';
    } finally {
      _isLoadingCalendar = false;
      notifyListeners();
    }
  }

  Future<void> fetchEventById(String id) async {
    _isLoadingDetail = true;
    _error = null;
    notifyListeners();
    try {
      final res = await ApiService.getEventById(id);
      if (res['event'] is Map<String, dynamic>) {
        _selectedEvent = res['event'] as Map<String, dynamic>;
      }
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Unable to load event details.';
    } finally {
      _isLoadingDetail = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>?> toggleRsvp(String eventId) async {
    _error = null;
    try {
      final res = await ApiService.toggleEventRsvp(eventId);
      final isRsvped = res['isRsvped'] == true;
      final rsvpCount = (res['rsvpCount'] as num?)?.toInt();
      if (_selectedEvent != null &&
          _selectedEvent!['_id']?.toString() == eventId) {
        _selectedEvent = {
          ..._selectedEvent!,
          'isRsvped': isRsvped,
          if (rsvpCount != null) 'rsvpCount': rsvpCount,
        };
      }
      _events = _events.map((e) {
        if (e['_id']?.toString() == eventId) {
          return {
            ...e,
            'isRsvped': isRsvped,
            if (rsvpCount != null) 'rsvpCount': rsvpCount,
          };
        }
        return e;
      }).toList();
      notifyListeners();
      return res;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return null;
    } catch (_) {
      _error = 'Unable to update RSVP.';
      notifyListeners();
      return null;
    }
  }

  Future<Map<String, dynamic>?> toggleReminder(String eventId) async {
    _error = null;
    try {
      final res = await ApiService.toggleEventReminder(eventId);
      final hasReminder = res['hasReminder'] == true;
      if (_selectedEvent != null &&
          _selectedEvent!['_id']?.toString() == eventId) {
        _selectedEvent = {
          ..._selectedEvent!,
          'hasReminder': hasReminder,
        };
      }
      notifyListeners();
      return res;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return null;
    } catch (_) {
      _error = 'Unable to update reminder.';
      notifyListeners();
      return null;
    }
  }
}

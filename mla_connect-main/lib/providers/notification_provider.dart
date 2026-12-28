import 'package:flutter/foundation.dart';
import 'package:mla_connect_/services/api_client.dart';
import 'package:mla_connect_/services/api_service.dart';

class NotificationProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _notifications = [];
  int _unreadCount = 0;
  bool _isLoading = false;
  String? _error;

  List<Map<String, dynamic>> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchNotifications({String filter = 'all'}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await ApiService.getNotifications(filter: filter);
      final list = (res['notifications'] as List<dynamic>?) ?? [];
      _notifications = list.whereType<Map<String, dynamic>>().toList();
      _unreadCount = (res['unreadCount'] as num?)?.toInt() ??
          _notifications.where((n) => n['isRead'] != true).length;
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Unable to load notifications.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAsRead(String id) async {
    try {
      await ApiService.markNotificationRead(id);
      _notifications = _notifications.map((n) {
        if (n['_id']?.toString() == id) {
          return {...n, 'isRead': true};
        }
        return n;
      }).toList();
      _unreadCount = _notifications.where((n) => n['isRead'] != true).length;
      notifyListeners();
    } catch (_) {
      // Ignore transient error
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await ApiService.markAllNotificationsRead();
      _notifications =
          _notifications.map((n) => {...n, 'isRead': true}).toList();
      _unreadCount = 0;
      notifyListeners();
    } catch (_) {
      // Ignore transient error
    }
  }
}

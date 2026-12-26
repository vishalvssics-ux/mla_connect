import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const String _tokenKey = 'mlaconnect_jwt_token';
  static const String _sessionKey = 'mlaconnect_session_id';
  static const String _userKey = 'mlaconnect_user_json';

  String? _token;
  String? _sessionId;
  Map<String, dynamic>? _currentUser;

  final ValueNotifier<Map<String, dynamic>?> currentUserNotifier =
      ValueNotifier<Map<String, dynamic>?>(null);

  String get baseUrl {
    if (_envBaseUrl.isNotEmpty) {
      return _envBaseUrl.endsWith('/')
          ? _envBaseUrl.substring(0, _envBaseUrl.length - 1)
          : _envBaseUrl;
    }
    if (kIsWeb) {
      return 'http://localhost:5000';
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5000';
    }
    return 'http://127.0.0.1:5000';
  }

  String? get token => _token;
  String? get sessionId => _sessionId;
  Map<String, dynamic>? get currentUser => _currentUser;
  bool get isLoggedIn => _token != null && _token!.isNotEmpty;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_tokenKey);
    _sessionId = prefs.getString(_sessionKey);
    final rawUser = prefs.getString(_userKey);
    if (rawUser != null && rawUser.isNotEmpty) {
      try {
        _currentUser = jsonDecode(rawUser) as Map<String, dynamic>;
        currentUserNotifier.value = _currentUser;
      } catch (_) {
        _currentUser = null;
      }
    }
  }

  Future<void> saveAuth({
    required String token,
    String? sessionId,
    Map<String, dynamic>? user,
  }) async {
    _token = token;
    _sessionId = sessionId;
    if (user != null) {
      _currentUser = user;
      currentUserNotifier.value = user;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    if (sessionId != null) {
      await prefs.setString(_sessionKey, sessionId);
    }
    if (user != null) {
      await prefs.setString(_userKey, jsonEncode(user));
    }
  }

  Future<void> updateCachedUser(Map<String, dynamic> user) async {
    _currentUser = user;
    currentUserNotifier.value = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user));
  }

  Future<void> clearAuth() async {
    _token = null;
    _sessionId = null;
    _currentUser = null;
    currentUserNotifier.value = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_sessionKey);
    await prefs.remove(_userKey);
  }

  Map<String, String> _headers({bool json = true}) {
    final headers = <String, String>{};
    if (json) {
      headers['Content-Type'] = 'application/json';
    }
    if (_token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  Uri _buildUri(String path, [Map<String, String?>? queryParams]) {
    final cleanPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$baseUrl$cleanPath');
    if (queryParams == null || queryParams.isEmpty) return uri;
    final filtered = <String, String>{};
    queryParams.forEach((key, value) {
      if (value != null && value.isNotEmpty) {
        filtered[key] = value;
      }
    });
    if (filtered.isEmpty) return uri;
    return uri.replace(queryParameters: filtered);
  }

  Map<String, dynamic> _parseResponse(http.Response response) {
    Map<String, dynamic> decoded = {};
    if (response.body.isNotEmpty) {
      try {
        final raw = jsonDecode(response.body);
        if (raw is Map<String, dynamic>) {
          decoded = raw;
        } else {
          decoded = {'data': raw};
        }
      } catch (_) {
        decoded = {'message': response.body};
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    final message = (decoded['message'] as String?) ??
        'Request failed (${response.statusCode})';
    throw ApiException(message, statusCode: response.statusCode);
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String?>? query,
  }) async {
    try {
      final res = await http
          .get(_buildUri(path, query), headers: _headers(json: false))
          .timeout(const Duration(seconds: 15));
      return _parseResponse(res);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException('Server request timed out. Please try again.');
    } catch (_) {
      throw const ApiException(
        'Cannot connect to server. Please make sure the backend is running.',
      );
    }
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    try {
      final res = await http
          .post(
            _buildUri(path),
            headers: _headers(),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(const Duration(seconds: 15));
      return _parseResponse(res);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException('Server request timed out. Please try again.');
    } catch (_) {
      throw const ApiException(
        'Cannot connect to server. Please make sure the backend is running.',
      );
    }
  }

  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    try {
      final res = await http
          .put(
            _buildUri(path),
            headers: _headers(),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(const Duration(seconds: 15));
      return _parseResponse(res);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException('Server request timed out. Please try again.');
    } catch (_) {
      throw const ApiException(
        'Cannot connect to server. Please make sure the backend is running.',
      );
    }
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    try {
      final res = await http
          .patch(
            _buildUri(path),
            headers: _headers(),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(const Duration(seconds: 15));
      return _parseResponse(res);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException('Server request timed out. Please try again.');
    } catch (_) {
      throw const ApiException(
        'Cannot connect to server. Please make sure the backend is running.',
      );
    }
  }

  Future<Map<String, dynamic>> delete(String path) async {
    try {
      final res = await http
          .delete(_buildUri(path), headers: _headers(json: false))
          .timeout(const Duration(seconds: 15));
      return _parseResponse(res);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException('Server request timed out. Please try again.');
    } catch (_) {
      throw const ApiException(
        'Cannot connect to server. Please make sure the backend is running.',
      );
    }
  }

  Future<Map<String, dynamic>> postMultipart(
    String path, {
    required Map<String, String> fields,
    String fileField = 'photos',
    List<XFile> files = const [],
  }) async {
    try {
      final request = http.MultipartRequest('POST', _buildUri(path));
      if (_token != null && _token!.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $_token';
      }
      request.fields.addAll(fields);

      for (final file in files) {
        final bytes = await file.readAsBytes();
        request.files.add(
          http.MultipartFile.fromBytes(
            fileField,
            bytes,
            filename: file.name,
          ),
        );
      }

      final streamed = await request.send().timeout(const Duration(seconds: 30));
      final res = await http.Response.fromStream(streamed);
      return _parseResponse(res);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException('Upload timed out. Please try again.');
    } catch (_) {
      throw const ApiException(
        'Cannot connect to server. Please make sure the backend is running.',
      );
    }
  }
}

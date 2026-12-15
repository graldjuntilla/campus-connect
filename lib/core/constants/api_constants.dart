import 'package:flutter/foundation.dart';

class ApiConstants {
  ApiConstants._();

  static const String _configuredBaseUrl = String.fromEnvironment('BASE_URL');

  /// Canonical versioned API base URL (`/api/v1`).
  /// Pass `--dart-define=BASE_URL=https://api.example.com/api/v1` for release builds.
  static String get baseUrl {
    if (_configuredBaseUrl.isNotEmpty) {
      final trimmed = _configuredBaseUrl.replaceAll(RegExp(r'/+$'), '');
      if (trimmed.endsWith('/api/v1')) return trimmed;
      if (trimmed.endsWith('/api')) return '$trimmed/v1';
      return '$trimmed/api/v1';
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8001/api/v1';
    }
    return 'http://127.0.0.1:8001/api/v1';
  }

  // Auth endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  static const String logoutAll = '/auth/logout-all';
  static const String me = '/auth/me';

  // Student CRUD endpoints
  static const String students = '/students';
  static String student(int id) => '/students/$id';

  // CampusConnect feature endpoints
  static const String announcements = '/announcements';
  static const String events = '/events';
  static String eventRsvp(int id) => '/events/$id/rsvp';
  static const String schedules = '/schedules';
  static const String grades = '/grades';
  static String grade(int id) => '/grades/$id';
  static const String notifications = '/notifications';
  static const String notificationsReadAll = '/notifications/read-all';
  static String notificationRead(int id) => '/notifications/$id/read';
  static String notification(int id) => '/notifications/$id';
  static const String chatbot = '/chatbot';
  static const String chatbotHistory = '/chatbot/history';

  // Pagination
  static const int defaultPerPage = 10;
}


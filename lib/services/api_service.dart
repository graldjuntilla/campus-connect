import 'package:dio/dio.dart';
import '../core/constants/api_constants.dart';
import '../core/network/dio_client.dart';
import '../models/announcement.dart';
import '../models/chatbot_message.dart';
import '../models/event.dart';
import '../models/grade.dart';
import '../models/schedule.dart';
import 'auth_service.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  Dio get _dio => DioClient().dio;

  Future<void> login({required String email, required String password}) async {
    await AuthService().login(email, password);
  }

  Future<bool> hasAuthToken() => AuthService().hasAuthToken();

  // --- ANNOUNCEMENTS ---
  Future<List<Announcement>> getAnnouncements({
    String? category,
    bool? pinned,
  }) async {
    final params = <String, dynamic>{};
    if (category != null) params['category'] = category;
    if (pinned == true) params['pinned'] = 'true';

    final response = await _dio.get(
      ApiConstants.announcements,
      queryParameters: params,
    );
    return (response.data['data'] as List)
        .map((j) => Announcement.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  // --- EVENTS ---
  Future<List<Event>> getEvents({String? category, String? status}) async {
    final params = <String, dynamic>{};
    if (category != null) params['category'] = category;
    if (status != null) params['status'] = status;

    final response = await _dio.get(
      ApiConstants.events,
      queryParameters: params,
    );
    return (response.data['data'] as List)
        .map((j) => Event.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> rsvpToEvent(int eventId) async {
    final response = await _dio.post(ApiConstants.eventRsvp(eventId));
    return response.data['data'] as Map<String, dynamic>;
  }

  // --- SCHEDULE ---
  Future<ScheduleData> getSchedule({
    String? schoolYear,
    String? semester,
  }) async {
    final params = <String, dynamic>{};
    if (schoolYear != null && schoolYear.isNotEmpty) {
      params['school_year'] = schoolYear;
    }
    if (semester != null && semester.isNotEmpty) {
      params['semester'] = semester;
    }
    final response = await _dio.get(
      ApiConstants.schedules,
      queryParameters: params.isEmpty ? null : params,
    );
    return ScheduleData.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  // --- GRADES (Module 10 GradeBook) ---
  Future<GradeBookData> getGrades({
    String? schoolYear,
    String? semester,
  }) async {
    final params = <String, dynamic>{};
    if (schoolYear != null && schoolYear.isNotEmpty) {
      params['school_year'] = schoolYear;
    }
    if (semester != null && semester.isNotEmpty) {
      params['semester'] = semester;
    }
    final response = await _dio.get(
      ApiConstants.grades,
      queryParameters: params.isEmpty ? null : params,
    );
    return GradeBookData.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  // --- NOTIFICATIONS ---
  Future<Map<String, dynamic>> getNotifications({
    bool unreadOnly = false,
    String? type,
  }) async {
    final params = <String, dynamic>{};
    if (unreadOnly) params['unread'] = 'true';
    if (type != null) params['type'] = type;

    final response = await _dio.get(
      ApiConstants.notifications,
      queryParameters: params,
    );
    return response.data['data'] as Map<String, dynamic>;
  }

  Future<void> markNotificationRead(int notificationId) async {
    await _dio.patch(ApiConstants.notificationRead(notificationId));
  }

  Future<int> markAllNotificationsRead() async {
    final response = await _dio.patch(ApiConstants.notificationsReadAll);
    final data = response.data['data'] as Map<String, dynamic>?;
    return data?['marked_count'] as int? ?? 0;
  }

  Future<void> deleteNotification(int notificationId) async {
    await _dio.delete(ApiConstants.notification(notificationId));
  }

  // --- CHATBOT ---
  Future<ChatbotReply> sendChatMessage(
    String message, {
    String? conversationId,
  }) async {
    final response = await _dio.post(
      ApiConstants.chatbot,
      data: {
        'message': message,
        if (conversationId != null && conversationId.isNotEmpty)
          'conversation_id': conversationId,
      },
    );
    return ChatbotReply.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  Future<List<ChatbotMessageItem>> getChatHistory() async {
    final response = await _dio.get(ApiConstants.chatbotHistory);
    return (response.data['data'] as List)
        .map((j) => ChatbotMessageItem.fromJson(j as Map<String, dynamic>))
        .toList();
  }
}

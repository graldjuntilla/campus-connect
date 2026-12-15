import 'package:dio/dio.dart';
import '../core/constants/api_constants.dart';
import '../core/network/dio_client.dart';
import '../core/network/token_storage.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  Dio get _dio => DioClient().dio;

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _dio.post(
      ApiConstants.login,
      data: {'email': email, 'password': password},
    );
    final data = response.data['data'] as Map<String, dynamic>;
    await _saveAuthData(data);
    return data['user'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    String? studentId,
  }) async {
    final response = await _dio.post(
      ApiConstants.register,
      data: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': password,
        if (studentId != null && studentId.isNotEmpty) 'student_id': studentId,
      },
    );
    final data = response.data['data'] as Map<String, dynamic>;
    await _saveAuthData(data);
    return data['user'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getMe() async {
    final response = await _dio.get(ApiConstants.me);
    final user = response.data['data'] as Map<String, dynamic>;
    await TokenStorage.saveUser(user);
    return user;
  }

  Future<void> logout() async {
    try {
      await _dio.post(ApiConstants.logout);
    } catch (_) {
      // Always clear local credentials even if server logout fails.
    }
    await clearAuthData();
  }

  Future<Map<String, dynamic>> updateProfile({
    String? name,
    String? studentId,
  }) async {
    final response = await _dio.put(
      ApiConstants.me,
      data: {
        if (name != null) 'name': name,
        if (studentId != null) 'student_id': studentId,
      },
    );
    final user = response.data['data'] as Map<String, dynamic>;
    await TokenStorage.saveUser(user);
    return user;
  }

  Future<Map<String, dynamic>?> getCachedUser() => TokenStorage.readUser();

  Future<bool> hasAuthToken() async {
    final token = await TokenStorage.readToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> _saveAuthData(Map<String, dynamic> data) async {
    final token = data['token'] as String?;
    if (token == null || token.isEmpty) {
      throw const FormatException('The API did not return an authentication token.');
    }
    await TokenStorage.saveToken(token);
    final user = data['user'];
    if (user is Map<String, dynamic>) {
      await TokenStorage.saveUser(user);
    }
  }

  Future<void> clearAuthData() => TokenStorage.clearAll();
}


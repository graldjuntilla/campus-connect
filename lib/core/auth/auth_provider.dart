import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/auth_service.dart';
import '../network/token_storage.dart';

class AuthController extends ChangeNotifier {
  final AuthService _authService;

  AuthController({
    AuthService? authService,
    bool initialInitialized = false,
    bool initialAuthenticated = false,
    Map<String, dynamic>? initialUser,
  })  : _authService = authService ?? AuthService(),
        _isInitialized = initialInitialized,
        _isAuthenticated = initialAuthenticated,
        _user = initialUser;

  bool _isInitialized;
  bool _isAuthenticated;
  Map<String, dynamic>? _user;
  String? _error;

  bool get isInitialized => _isInitialized;
  bool get isAuthenticated => _isAuthenticated;
  Map<String, dynamic>? get user => _user;
  String? get error => _error;
  String get role => (_user?['role'] as String?) ?? 'student';
  bool get isStaff => role == 'admin' || role == 'faculty';

  Future<void> initialize() async {
    _error = null;
    final token = await TokenStorage.readToken();
    if (token == null || token.isEmpty) {
      _user = null;
      _isAuthenticated = false;
      _isInitialized = true;
      notifyListeners();
      return;
    }

    try {
      final me = await _authService.getMe();
      _user = me;
      _isAuthenticated = true;
      _isInitialized = true;
      notifyListeners();
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await _authService.clearAuthData();
        _user = null;
        _isAuthenticated = false;
        _isInitialized = true;
        notifyListeners();
      } else {
        final cached = await _authService.getCachedUser();
        if (cached != null) {
          _user = cached;
          _isAuthenticated = true;
          _isInitialized = true;
          notifyListeners();
        } else {
          _error = 'Cannot connect to server.';
          _isInitialized = false;
          notifyListeners();
        }
      }
    } catch (_) {
      _error = 'Cannot connect to server.';
      _isInitialized = false;
      notifyListeners();
    }
  }

  void setAuthenticated(Map<String, dynamic> user) {
    _user = user;
    _isAuthenticated = true;
    _isInitialized = true;
    _error = null;
    notifyListeners();
  }

  void setUnauthenticated() {
    _user = null;
    _isAuthenticated = false;
    _isInitialized = true;
    _error = null;
    notifyListeners();
  }

  Future<void> logout() async {
    await _authService.logout();
    setUnauthenticated();
  }
}

final authControllerProvider = ChangeNotifierProvider<AuthController>((ref) {
  return AuthController();
});

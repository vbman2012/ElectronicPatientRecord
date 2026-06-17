import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api_client.dart';
import '../core/constants.dart';
import '../models/user.dart';

class AuthService extends ChangeNotifier {
  final ApiClient _apiClient = ApiClient();
  UserModel? _currentUser;
  bool _isLoading = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(ApiConstants.keyToken);
      if (token != null && token.isNotEmpty) {
        await fetchCurrentUser();
      }
    } catch (e) {
      await logout();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchCurrentUser() async {
    try {
      final response = await _apiClient.get('/auth/me');
      _currentUser = UserModel.fromJson(response);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _apiClient.post('/auth/login', body: {
        'email': email,
        'password': password,
      });

      final accessToken = response['access_token'];
      final refreshToken = response['refresh_token'];

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(ApiConstants.keyToken, accessToken);
      await prefs.setString(ApiConstants.keyRefreshToken, refreshToken);

      await fetchCurrentUser();
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(ApiConstants.keyToken);
    await prefs.remove(ApiConstants.keyRefreshToken);
    notifyListeners();
  }

  Future<void> resetPassword(String oldPassword, String newPassword) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _apiClient.post('/auth/reset-password', body: {
        'old_password': oldPassword,
        'new_password': newPassword,
      });
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

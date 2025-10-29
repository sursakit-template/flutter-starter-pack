import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:logger/logger.dart';
import '../../domain/entities/auth_result.dart';
import '../../domain/entities/login_request.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../../core/constants/app_constants.dart';

class AuthRepositoryImpl implements AuthRepository {
  final http.Client httpClient;
  final SharedPreferences sharedPreferences;
  final Logger logger;

  AuthRepositoryImpl({
    required this.httpClient,
    required this.sharedPreferences,
    required this.logger,
  });

  @override
  Future<AuthResult> login(LoginRequest request) async {
    try {
      logger.i('Attempting login for user: ${request.username}');
      
      // Simulate API call - Replace with actual API endpoint
      await Future.delayed(const Duration(seconds: 2)); // Simulate network delay
      
      // Mock successful login response
      final mockResponse = {
        'user': {
          'id': '1',
          'username': request.username,
          'email': '${request.username}@example.com',
          'profileImageUrl': null,
          'createdAt': DateTime.now().toIso8601String(),
        },
        'token': 'mock_jwt_token_${DateTime.now().millisecondsSinceEpoch}',
      };

      final authResult = AuthResult.fromJson(mockResponse);
      
      // Save token and user data
      await saveToken(authResult.token);
      await sharedPreferences.setString(AppConstants.userKey, jsonEncode(authResult.user.toJson()));
      await sharedPreferences.setBool(AppConstants.isLoggedInKey, true);
      
      logger.i('Login successful for user: ${request.username}');
      return authResult;
      
    } catch (e) {
      logger.e('Login failed: $e');
      throw Exception('Login failed: ${e.toString()}');
    }
  }

  @override
  Future<void> logout() async {
    try {
      logger.i('Logging out user');
      await clearToken();
      await sharedPreferences.remove(AppConstants.userKey);
      await sharedPreferences.setBool(AppConstants.isLoggedInKey, false);
      logger.i('Logout successful');
    } catch (e) {
      logger.e('Logout failed: $e');
      throw Exception('Logout failed: ${e.toString()}');
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    try {
      final token = await getToken();
      final isLoggedIn = sharedPreferences.getBool(AppConstants.isLoggedInKey) ?? false;
      return token != null && isLoggedIn;
    } catch (e) {
      logger.e('Error checking login status: $e');
      return false;
    }
  }

  @override
  Future<String?> getToken() async {
    try {
      return sharedPreferences.getString(AppConstants.tokenKey);
    } catch (e) {
      logger.e('Error getting token: $e');
      return null;
    }
  }

  @override
  Future<void> saveToken(String token) async {
    try {
      await sharedPreferences.setString(AppConstants.tokenKey, token);
    } catch (e) {
      logger.e('Error saving token: $e');
      throw Exception('Failed to save token');
    }
  }

  @override
  Future<void> clearToken() async {
    try {
      await sharedPreferences.remove(AppConstants.tokenKey);
    } catch (e) {
      logger.e('Error clearing token: $e');
      throw Exception('Failed to clear token');
    }
  }
}

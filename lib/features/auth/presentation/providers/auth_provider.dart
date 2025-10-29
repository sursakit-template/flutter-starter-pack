import 'package:flutter/material.dart';
import 'package:logger/logger.dart';
import '../../domain/entities/auth_state.dart';
import '../../domain/entities/login_request.dart';
import '../../domain/usecases/login_usecase.dart';

class AuthProvider extends ChangeNotifier {
  final LoginUseCase loginUseCase;
  final Logger logger;

  AuthProvider({
    required this.loginUseCase,
    required this.logger,
  });

  AuthState _state = const AuthInitial();
  AuthState get state => _state;

  bool get isLoading => _state is AuthLoading;
  bool get isAuthenticated => _state is AuthAuthenticated;
  bool get isUnauthenticated => _state is AuthUnauthenticated;
  String? get errorMessage => _state is AuthError ? (_state as AuthError).message : null;
  String? get username => _state is AuthAuthenticated ? (_state as AuthAuthenticated).username : null;

  Future<void> login(String username, String password) async {
    try {
      _state = const AuthLoading();
      notifyListeners();

      logger.i('Starting login process for user: $username');

      final request = LoginRequest(username: username, password: password);
      final result = await loginUseCase(request);

      _state = AuthAuthenticated(
        token: result.token,
        username: result.user.username,
      );

      logger.i('Login successful for user: $username');
      notifyListeners();
    } catch (e) {
      logger.e('Login failed: $e');
      _state = AuthError(e.toString());
      notifyListeners();
    }
  }

  void logout() {
    _state = const AuthUnauthenticated();
    notifyListeners();
  }

  void clearError() {
    if (_state is AuthError) {
      _state = const AuthInitial();
      notifyListeners();
    }
  }
}

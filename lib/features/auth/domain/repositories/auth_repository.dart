import '../entities/auth_result.dart';
import '../entities/login_request.dart';

abstract class AuthRepository {
  Future<AuthResult> login(LoginRequest request);
  Future<void> logout();
  Future<bool> isLoggedIn();
  Future<String?> getToken();
  Future<void> saveToken(String token);
  Future<void> clearToken();
}

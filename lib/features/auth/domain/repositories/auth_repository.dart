import '../entities/auth_user.dart';

abstract class AuthRepository {
  Stream<AuthUser?> watchAuthState();

  Future<AuthUser> register({required String email, required String password});

  Future<AuthUser> login({required String email, required String password});

  Future<void> logout();

  Future<String> getIdToken();
}

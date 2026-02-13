import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/app_exception.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/auth_user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._firebaseAuth);

  final FirebaseAuth _firebaseAuth;

  @override
  Stream<AuthUser?> watchAuthState() {
    return _firebaseAuth.authStateChanges().map((User? user) {
      if (user == null) {
        return null;
      }
      return AuthUserModel.fromFirebaseUser(user);
    });
  }

  @override
  Future<AuthUser> register({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential credential = await _firebaseAuth
          .createUserWithEmailAndPassword(email: email, password: password);
      final User? user = credential.user;
      if (user == null) {
        throw const AppException('Unable to register user.');
      }
      return AuthUserModel.fromFirebaseUser(user);
    } on FirebaseAuthException catch (e) {
      throw AppException(e.message ?? 'Registration failed.', code: e.code);
    }
  }

  @override
  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential credential = await _firebaseAuth
          .signInWithEmailAndPassword(email: email, password: password);
      final User? user = credential.user;
      if (user == null) {
        throw const AppException('Unable to login user.');
      }
      return AuthUserModel.fromFirebaseUser(user);
    } on FirebaseAuthException catch (e) {
      throw AppException(e.message ?? 'Login failed.', code: e.code);
    }
  }

  @override
  Future<void> logout() {
    return _firebaseAuth.signOut();
  }

  @override
  Future<String> getIdToken() async {
    final User? user = _firebaseAuth.currentUser;
    if (user == null) {
      throw const AppException('No authenticated user found.');
    }
    final String? token = await user.getIdToken(true);
    if (token == null || token.isEmpty) {
      throw const AppException('Unable to obtain Firebase ID token.');
    }
    return token;
  }
}

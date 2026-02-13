import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/error/app_exception.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/usecases/get_id_token_use_case.dart';
import '../../domain/usecases/login_use_case.dart';
import '../../domain/usecases/logout_use_case.dart';
import '../../domain/usecases/register_use_case.dart';
import '../../domain/usecases/watch_auth_state_use_case.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required LoginUseCase loginUseCase,
    required RegisterUseCase registerUseCase,
    required LogoutUseCase logoutUseCase,
    required WatchAuthStateUseCase watchAuthStateUseCase,
    required GetIdTokenUseCase getIdTokenUseCase,
  }) : _loginUseCase = loginUseCase,
       _registerUseCase = registerUseCase,
       _logoutUseCase = logoutUseCase,
       _watchAuthStateUseCase = watchAuthStateUseCase,
       _getIdTokenUseCase = getIdTokenUseCase {
    _authSubscription = _watchAuthStateUseCase().listen((AuthUser? authUser) {
      _user = authUser;
      _isBootstrapping = false;
      notifyListeners();
    });
  }

  final LoginUseCase _loginUseCase;
  final RegisterUseCase _registerUseCase;
  final LogoutUseCase _logoutUseCase;
  final WatchAuthStateUseCase _watchAuthStateUseCase;
  final GetIdTokenUseCase _getIdTokenUseCase;

  StreamSubscription<AuthUser?>? _authSubscription;

  AuthUser? _user;
  bool _isBootstrapping = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  AuthUser? get user => _user;
  bool get isBootstrapping => _isBootstrapping;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _user != null;

  Future<void> login({required String email, required String password}) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _loginUseCase(email: email, password: password);
    } on AppException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Unexpected error while logging in.';
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> register({
    required String email,
    required String password,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _registerUseCase(email: email, password: password);
    } on AppException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Unexpected error while registering.';
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _logoutUseCase();
    } on AppException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Unexpected error while logging out.';
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<String> getIdToken() {
    return _getIdTokenUseCase();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}

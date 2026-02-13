import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:solo_live_streaming/features/auth/domain/entities/auth_user.dart';
import 'package:solo_live_streaming/features/auth/domain/repositories/auth_repository.dart';
import 'package:solo_live_streaming/features/auth/domain/usecases/get_id_token_use_case.dart';
import 'package:solo_live_streaming/features/auth/domain/usecases/login_use_case.dart';
import 'package:solo_live_streaming/features/auth/domain/usecases/logout_use_case.dart';
import 'package:solo_live_streaming/features/auth/domain/usecases/register_use_case.dart';
import 'package:solo_live_streaming/features/auth/domain/usecases/watch_auth_state_use_case.dart';
import 'package:solo_live_streaming/features/auth/presentation/providers/auth_provider.dart';

class FakeAuthRepository implements AuthRepository {
  final StreamController<AuthUser?> _controller =
      StreamController<AuthUser?>.broadcast();

  AuthUser? _currentUser;

  @override
  Stream<AuthUser?> watchAuthState() => _controller.stream;

  @override
  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    _currentUser = AuthUser(uid: 'uid-login', email: email);
    _controller.add(_currentUser);
    return _currentUser!;
  }

  @override
  Future<void> logout() async {
    _currentUser = null;
    _controller.add(null);
  }

  @override
  Future<AuthUser> register({
    required String email,
    required String password,
  }) async {
    _currentUser = AuthUser(uid: 'uid-register', email: email);
    _controller.add(_currentUser);
    return _currentUser!;
  }

  @override
  Future<String> getIdToken() async {
    return 'fake-id-token';
  }

  void dispose() {
    _controller.close();
  }
}

void main() {
  group('AuthProvider', () {
    late FakeAuthRepository repository;
    late AuthProvider provider;

    setUp(() {
      repository = FakeAuthRepository();
      provider = AuthProvider(
        loginUseCase: LoginUseCase(repository),
        registerUseCase: RegisterUseCase(repository),
        logoutUseCase: LogoutUseCase(repository),
        watchAuthStateUseCase: WatchAuthStateUseCase(repository),
        getIdTokenUseCase: GetIdTokenUseCase(repository),
      );
    });

    tearDown(() {
      repository.dispose();
      provider.dispose();
    });

    test('register updates auth user state', () async {
      await provider.register(email: 'host@example.com', password: '123456');

      await Future<void>.delayed(Duration.zero);

      expect(provider.user, isNotNull);
      expect(provider.user?.email, 'host@example.com');
    });

    test('logout clears auth user state', () async {
      await provider.login(email: 'viewer@example.com', password: '123456');
      await Future<void>.delayed(Duration.zero);
      expect(provider.user, isNotNull);

      await provider.logout();
      await Future<void>.delayed(Duration.zero);

      expect(provider.user, isNull);
    });
  });
}

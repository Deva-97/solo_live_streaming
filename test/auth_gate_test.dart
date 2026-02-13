import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:solo_live_streaming/features/auth/domain/entities/auth_user.dart';
import 'package:solo_live_streaming/features/auth/domain/repositories/auth_repository.dart';
import 'package:solo_live_streaming/features/auth/domain/usecases/get_id_token_use_case.dart';
import 'package:solo_live_streaming/features/auth/domain/usecases/login_use_case.dart';
import 'package:solo_live_streaming/features/auth/domain/usecases/logout_use_case.dart';
import 'package:solo_live_streaming/features/auth/domain/usecases/register_use_case.dart';
import 'package:solo_live_streaming/features/auth/domain/usecases/watch_auth_state_use_case.dart';
import 'package:solo_live_streaming/features/auth/presentation/providers/auth_provider.dart';
import 'package:solo_live_streaming/features/auth/presentation/screens/auth_gate.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AuthUser? initialUser}) : _currentUser = initialUser {
    if (initialUser != null) {
      scheduleMicrotask(() => _controller.add(initialUser));
    }
  }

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
  Future<String> getIdToken() async => 'fake-id-token';

  void dispose() {
    _controller.close();
  }
}

void main() {
  testWidgets('AuthGate goes directly to Home when user already logged in', (
    WidgetTester tester,
  ) async {
    final FakeAuthRepository repository = FakeAuthRepository(
      initialUser: const AuthUser(uid: 'host-1', email: 'host@example.com'),
    );

    final AuthProvider authProvider = AuthProvider(
      loginUseCase: LoginUseCase(repository),
      registerUseCase: RegisterUseCase(repository),
      logoutUseCase: LogoutUseCase(repository),
      watchAuthStateUseCase: WatchAuthStateUseCase(repository),
      getIdTokenUseCase: GetIdTokenUseCase(repository),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthProvider>.value(
        value: authProvider,
        child: const MaterialApp(home: AuthGate()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Go Live (Host)'), findsOneWidget);
    expect(find.text('Need an account? Register'), findsNothing);

    repository.dispose();
    authProvider.dispose();
  });
}

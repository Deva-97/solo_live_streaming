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
import 'package:solo_live_streaming/features/auth/presentation/screens/auth_screen.dart';

class FakeAuthRepository implements AuthRepository {
  final StreamController<AuthUser?> _controller =
      StreamController<AuthUser?>.broadcast();

  @override
  Stream<AuthUser?> watchAuthState() => _controller.stream;

  @override
  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    final AuthUser user = AuthUser(uid: 'uid', email: email);
    _controller.add(user);
    return user;
  }

  @override
  Future<void> logout() async {
    _controller.add(null);
  }

  @override
  Future<AuthUser> register({
    required String email,
    required String password,
  }) async {
    final AuthUser user = AuthUser(uid: 'uid', email: email);
    _controller.add(user);
    return user;
  }

  @override
  Future<String> getIdToken() async => 'token';

  void dispose() {
    _controller.close();
  }
}

void main() {
  testWidgets('Auth screen toggles between login and register', (
    WidgetTester tester,
  ) async {
    final FakeAuthRepository repository = FakeAuthRepository();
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
        child: const MaterialApp(home: AuthScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('Login'), findsWidgets);
    expect(find.text('Need an account? Register'), findsOneWidget);

    await tester.tap(find.text('Need an account? Register'));
    await tester.pumpAndSettle();

    expect(find.text('Register'), findsWidgets);
    expect(find.text('Already have an account? Login'), findsOneWidget);

    repository.dispose();
    authProvider.dispose();
  });
}

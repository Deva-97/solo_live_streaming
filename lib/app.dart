import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/di/service_locator.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/auth/presentation/screens/auth_gate.dart';
import 'features/live/presentation/providers/live_session_provider.dart';
import 'features/rooms/presentation/providers/rooms_provider.dart';

class SoloLiveStreamingApp extends StatelessWidget {
  const SoloLiveStreamingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(
            loginUseCase: ServiceLocator.loginUseCase,
            registerUseCase: ServiceLocator.registerUseCase,
            logoutUseCase: ServiceLocator.logoutUseCase,
            watchAuthStateUseCase: ServiceLocator.watchAuthStateUseCase,
            getIdTokenUseCase: ServiceLocator.getIdTokenUseCase,
          ),
        ),
        ChangeNotifierProvider<RoomsProvider>(
          create: (_) => RoomsProvider(
            watchLiveRoomsUseCase: ServiceLocator.watchLiveRoomsUseCase,
            startLiveRoomUseCase: ServiceLocator.startLiveRoomUseCase,
            endLiveRoomUseCase: ServiceLocator.endLiveRoomUseCase,
          ),
        ),
        ChangeNotifierProvider<LiveSessionProvider>(
          create: (_) => LiveSessionProvider(
            fetchLiveTokenUseCase: ServiceLocator.fetchLiveTokenUseCase,
          ),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Solo Live Streaming',
        theme: AppTheme.light,
        home: const AuthGate(),
      ),
    );
  }
}

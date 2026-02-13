import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../home/presentation/screens/home_screen.dart';
import '../providers/auth_provider.dart';
import 'auth_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder:
          (BuildContext context, AuthProvider authProvider, Widget? child) {
            if (authProvider.isBootstrapping) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            if (!authProvider.isLoggedIn) {
              return const AuthScreen();
            }

            return const HomeScreen();
          },
    );
  }
}

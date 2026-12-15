// lib/main.dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'config/firebase_config.dart';
import 'config/theme_config.dart';
import 'auth/login_screen.dart';
import 'dashboard/dashboard_screen.dart';
import 'services/network_service.dart';

final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.dark);
final ValueNotifier<Color> accentColorNotifier = ValueNotifier(CinemaMeshTheme.primaryNeonRed);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: CinemaFirebaseConfig.currentPlatform);

  // Load saved local tunnel parameters safely across device reboots
  await MeshNetworkService.loadSavedTunnelAddress();

  runApp(const RootAppOrchestrator());
}

class RootAppOrchestrator extends StatelessWidget {
  const RootAppOrchestrator({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([themeNotifier, accentColorNotifier]),
      builder: (context, _) {
        final currentMode = themeNotifier.value;
        final currentAccent = accentColorNotifier.value;

        return MaterialApp(
          title: 'Cinema AI Lounge',
          theme: CinemaMeshTheme.generateTheme(Brightness.light, currentAccent),
          darkTheme: CinemaMeshTheme.generateTheme(Brightness.dark, currentAccent),
          themeMode: currentMode,
          home: const AuthRouterSwitch(),
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}

class AuthRouterSwitch extends StatelessWidget {
  const AuthRouterSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: CinemaMeshTheme.primaryNeonRed),
            ),
          );
        }

        if (snap.hasData && snap.data != null) {
          return CinemaOrchestrationDashboard(user: snap.data!);
        }

        return const StandaloneLoginScreen();
      },
    );
  }
}

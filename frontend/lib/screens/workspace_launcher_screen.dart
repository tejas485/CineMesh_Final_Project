// lib/screens/workspace_launcher_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../config/theme_config.dart';
import '../services/kernel_validator_service.dart';
import 'workspace_session_screen.dart';

class WorkspaceLauncherScreen extends StatefulWidget {
  const WorkspaceLauncherScreen({super.key});

  @override
  State<WorkspaceLauncherScreen> createState() => _WorkspaceLauncherScreenState();
}

class _WorkspaceLauncherScreenState extends State<WorkspaceLauncherScreen> {
  Timer? _pollingTimer;
  String _currentStepMessage = "Waking up Kaggle cluster nodes...";
  bool _isLoaderActive = true;
  String? _fatalErrorFound;

  // ─── OPTION B ENVIRONMENT VARIABLES SECURE INJECTION MATRIX ───
  static const String _kaggleUser = String.fromEnvironment('KAGGLE_USER', defaultValue: "tejasmali1234");
  static const String _kaggleKey = String.fromEnvironment('KAGGLE_KEY', defaultValue: "");
  static const String _kernelSlug = "cinemesh-core-backend-kernel";

  @override
  void initState() {
    super.initState();
    _startHeadlessLogPollingLoop();
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  void _startHeadlessLogPollingLoop() {
    if (_kaggleKey.isEmpty) {
      setState(() {
        _isLoaderActive = false;
        _fatalErrorFound = "Security Error: Compilation API Key environment variable missing.\nBuild the app using --dart-define=KAGGLE_KEY=your_key";
      });
      return;
    }

    _pollingTimer = Timer.periodic(const Duration(seconds: 4), (timer) async {
      final analysis = await KernelValidatorService.inspectAndVerifyLogs(
        username: _kaggleUser,
        apiKey: _kaggleKey,
        kernelSlug: _kernelSlug,
      );

      if (!mounted) return;

      if (analysis["status"] == "SUCCESS") {
        timer.cancel();
        _fetchTunnelLinkAndLaunchWorkspace();
      } else if (analysis["status"] == "CRASH" || analysis["status"] == "ERROR") {
        timer.cancel();
        setState(() {
          _isLoaderActive = false;
          _fatalErrorFound = analysis["msg"];
        });
      } else {
        setState(() {
          _currentStepMessage = analysis["msg"];
        });
      }
    });
  }

  Future<void> _fetchTunnelLinkAndLaunchWorkspace() async {
    setState(() => _currentStepMessage = "Securing active terminal streams...");
    final String userUid = FirebaseAuth.instance.currentUser?.uid ?? "";

    // Pull variables synced out of your massive Python cell REST runtime directly into Firestore
    final snapshot = await FirebaseFirestore.instance.collection('cinema_users').doc(userUid).get();

    if (!mounted) return;

    if (snapshot.exists && snapshot.data() != null) {
      final data = snapshot.data()!;
      final String? liveTunnelUrl = data["current_tunnel_url"];

      if (liveTunnelUrl != null && liveTunnelUrl.isNotEmpty) {
        Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (routeCtx) => WorkspaceSessionScreen(
            kaggleUrl: "https://kaggle.com",
            localTunnelUrl: liveTunnelUrl,
            userUid: userUid,
          ),
        ));
        return;
      }
    }

    setState(() {
      _isLoaderActive = false;
      _fatalErrorFound = "Sync failure: Gateway logs verified SUCCESS, but target document fields missing inside Firestore.";
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? CinemaMeshTheme.deepSpaceBlack : Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_isLoaderActive) ...[
                const CircularProgressIndicator(color: CinemaMeshTheme.primaryNeonRed),
                const SizedBox(height: 28),
                const Text("CineMesh AI Core Initializer", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 8),
                Text(_currentStepMessage, style: const TextStyle(fontSize: 11, color: CinemaMeshTheme.mutedSubtleGrey), textAlign: TextAlign.center),
              ] else ...[
                const Icon(Icons.gpp_bad_outlined, color: CinemaMeshTheme.errorCrimson, size: 44),
                const SizedBox(height: 16),
                const Text("Initialization Halted", style: TextStyle(fontWeight: FontWeight.bold, color: CinemaMeshTheme.errorCrimson, fontSize: 14)),
                const SizedBox(height: 8),
                Text(_fatalErrorFound ?? "An unexpected processing fault occurred.", style: const TextStyle(fontSize: 11), textAlign: TextAlign.center),
                const SizedBox(height: 24),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: CinemaMeshTheme.primaryNeonRed, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Return to Lounge", style: TextStyle(color: Colors.white, fontSize: 12)),
                )
              ]
            ],
          ),
        ),
      ),
    );
  }
}

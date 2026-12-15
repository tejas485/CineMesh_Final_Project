// lib/screens/workspace_session_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import '../config/theme_config.dart';
import '../services/kernel_validator_service.dart';
import '../services/kaggle_storage_service.dart';

class WorkspaceSessionScreen extends StatefulWidget {
  final String kaggleUrl;
  final String localTunnelUrl;
  final String userUid;

  const WorkspaceSessionScreen({
    super.key,
    required this.kaggleUrl,
    required this.localTunnelUrl,
    required this.userUid,
  });

  @override
  State<WorkspaceSessionScreen> createState() => _WorkspaceSessionScreenState();
}

class _WorkspaceSessionScreenState extends State<WorkspaceSessionScreen> with WidgetsBindingObserver {
  InAppWebViewController? _kaggleController;
  InAppWebViewController? _tunnelController;

  Timer? _inactivityTimer;
  Timer? _diagnosticPollingTimer;

  bool _isPerformingDiagnostic = true;
  String _statusMessage = "Analyzing notebook initialization layers...";
  List<String> _errorLogsList = [];

  static const String _kernelSlug = "cinemesh-core-backend-kernel";

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startHeadlessLogPollingLoop();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _inactivityTimer?.cancel();
    _diagnosticPollingTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _terminateSessionChannels("App minimized to background channel context");
    }
  }

  void _startHeadlessLogPollingLoop() async {
    final credentials = await KaggleStorageService.getCredentials();
    final String username = credentials["username"] ?? "tejasmali1234";
    final String apiKey = credentials["apiKey"] ?? "";

    if (apiKey.isEmpty) {
      if (!mounted) return;
      setState(() {
        _isPerformingDiagnostic = false;
        _errorLogsList = ["Setup Error: No Kaggle API Key found in device storage cache."];
      });
      return;
    }

    _diagnosticPollingTimer = Timer.periodic(const Duration(seconds: 4), (timer) async {
      final analysis = await KernelValidatorService.inspectAndVerifyLogs(
        username: username,
        apiKey: apiKey,
        kernelSlug: _kernelSlug,
      );

      if (!mounted) return;

      if (analysis["status"] == "SUCCESS") {
        timer.cancel();
        setState(() {
          _isPerformingDiagnostic = false;
        });
        _startInactivityTimer();
      } else if (analysis["status"] == "CRASH" || analysis["status"] == "ERROR") {
        timer.cancel();
        setState(() {
          _isPerformingDiagnostic = false;
          _errorLogsList = [analysis["msg"] ?? "Fatal Execution Error."];
        });
      } else {
        setState(() {
          _statusMessage = analysis["msg"] ?? "Compiling tensors...";
        });
      }
    });
  }

  void _startInactivityTimer() {
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer(const Duration(minutes: 10), () {
      _terminateSessionChannels("Inactivity safety window timeout threshold reached");
    });
  }

  void _terminateSessionChannels(String reason) {
    _inactivityTimer?.cancel();
    _diagnosticPollingTimer?.cancel();
    setState(() {
      _isPerformingDiagnostic = false;
      _statusMessage = "Disconnected: $reason";
    });
    _kaggleController?.loadUrl(urlRequest: URLRequest(url: WebUri("about:blank")));
    _tunnelController?.loadUrl(urlRequest: URLRequest(url: WebUri("about:blank")));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isPerformingDiagnostic) {
      return Scaffold(
        backgroundColor: isDark ? CinemaMeshTheme.deepSpaceBlack : Colors.white,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(color: CinemaMeshTheme.primaryNeonRed),
                const SizedBox(height: 28),
                const Text("CineMesh AI Core Initializer", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 8),
                Text(_statusMessage, style: const TextStyle(fontSize: 11, color: CinemaMeshTheme.mutedSubtleGrey), textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      );
    }

    if (_errorLogsList.isNotEmpty) {
      return Scaffold(
        backgroundColor: isDark ? CinemaMeshTheme.deepSpaceBlack : Colors.white,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.gpp_bad_outlined, color: CinemaMeshTheme.errorCrimson, size: 44),
                const SizedBox(height: 16),
                const Text("Initialization Halted", style: TextStyle(fontWeight: FontWeight.bold, color: CinemaMeshTheme.errorCrimson, fontSize: 14)),
                const SizedBox(height: 8),
                Text(_errorLogsList.first, style: const TextStyle(fontSize: 11), textAlign: TextAlign.center),
                const SizedBox(height: 24),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: CinemaMeshTheme.primaryNeonRed, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Return to Lounge", style: TextStyle(color: Colors.white, fontSize: 12)),
                )
              ],
            ),
          ),
        ),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Dev Workspace Links', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          bottom: const TabBar(
            indicatorColor: CinemaMeshTheme.primaryNeonRed,
            tabs: [
              Tab(icon: Icon(Icons.code, size: 18), text: "Kaggle Workspace"),
              Tab(icon: Icon(Icons.leak_add, size: 18), text: "Local tunnel link"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            InAppWebView(
              initialUrlRequest: URLRequest(url: WebUri(widget.kaggleUrl)),
              onWebViewCreated: (c) => _kaggleController = c,
            ),
            InAppWebView(
              initialUrlRequest: URLRequest(url: WebUri(widget.localTunnelUrl)),
              onWebViewCreated: (c) => _tunnelController = c,
            ),
          ],
        ),
      ),
    );
  }
}

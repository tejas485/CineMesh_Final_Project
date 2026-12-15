// lib/services/kernel_validator_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class KernelValidatorService {
  /// Queries the headless Kaggle API interface and scans traces sequentially for checkpoints
  static Future<Map<String, dynamic>> inspectAndVerifyLogs({
    required String username,
    required String apiKey,
    required String kernelSlug,
  }) async {
    final String basicAuth = 'Basic ${base64Encode(utf8.encode('$username:$apiKey'))}';
    final targetUri = Uri.parse('https://kaggle.com');

    try {
      final response = await http.get(targetUri, headers: {'Authorization': basicAuth, 'Content-Type': 'application/json'});
      if (response.statusCode != 200) return {"status": "FAIL", "msg": "API Error: Network response code ${response.statusCode}"};

      final Map<String, dynamic> body = jsonDecode(response.body);
      final List<dynamic> lines = body["logLines"] ?? [];
      final String logTrace = lines.map((e) => e.toString()).join("\n");

      // 1. Guard check for unexpected runtime system exceptions
      if (logTrace.contains("Traceback (most recent call last):") || logTrace.contains("CUDA out of memory")) {
        return {"status": "CRASH", "msg": "Python execution exception caught inside log tree arrays."};
      }

      // 2. Scan trace sequentially for your exact printed milestone markers
      final List<String> mandatoryCheckpoints = [
        "[VALIDATOR_CHECKPOINT] Starting system initialization...",
        "[VALIDATOR_CHECKPOINT] Your TMDB database has been successfully mounted to runtime:",
        "[VALIDATOR_CHECKPOINT] RUNTIME GATEWAY SECURED: ENGINE FULLY DEPLOYED",
        "[VALIDATOR_CHECKPOINT] Server engine background thread initialized cleanly."
      ];

      for (var target in mandatoryCheckpoints) {
        if (!logTrace.contains(target)) {
          return {"status": "PENDING", "msg": "Processing architecture arrays... Current state marker: $target"};
        }
      }

      return {"status": "SUCCESS", "msg": "Green light active! Cloud workspace linked."};
    } catch (e) {
      return {"status": "ERROR", "msg": "Exception thrown during log verification: $e"};
    }
  }
}

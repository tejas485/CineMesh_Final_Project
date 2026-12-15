import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';

/// Calls the local CineMesh gateway. Do not embed server secrets in the mobile app.
class MeshNetworkService {
  static String gatewayUrl = const String.fromEnvironment('CINE_MESH_GATEWAY_URL', defaultValue: 'http://127.0.0.1:5000');
  static String apiKey = const String.fromEnvironment('CINE_MESH_API_KEY', defaultValue: 'local-dev-key-change-me');
  static Future<void> loadSavedTunnelAddress() async {}
  static Future<void> updateLocalTunnelUrl(String newUrl) async { gatewayUrl = newUrl.trim().replaceAll(RegExp(r'/+$'), ''); }
  static Future<bool> verifyTunnelLiveness() async {
    try { final r=await http.get(Uri.parse('$gatewayUrl/health')).timeout(const Duration(seconds:5)); return r.statusCode==200; } catch (_) { return false; }
  }
  static Future<Map<String,dynamic>?> dispatchSecurePayload(String textQuery,String userUid) async {
    try {
      final user=FirebaseAuth.instance.currentUser; final token=await user?.getIdToken();
      final r=await http.post(Uri.parse('$gatewayUrl/api/gateway/recommendations'),headers:{'Content-Type':'application/json','X-CineMesh-API-Key':apiKey,'X-Firebase-User-Token':token??''},body:jsonEncode({'history':[],'user_query':textQuery,'top_n':10})).timeout(const Duration(seconds:90));
      if(r.statusCode!=200){debugPrint('CineMesh API ${r.statusCode}: ${r.body}');return null;}
      final data=jsonDecode(r.body); if(data is Map<String,dynamic>) return data;
    } catch(e){debugPrint('CineMesh request failed: $e');}
    return null;
  }
  static Future<bool> dispatchWatchLaterFcmSignal(String movieTitle,String userUid) async => false;
}

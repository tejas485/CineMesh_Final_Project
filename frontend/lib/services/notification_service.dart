// lib/services/notification_service.dart
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class CinemaNotificationService {
  static final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  static const String channelId = "cinemesh_interactive_channel";
  static const String actionReplyKey = "interactive_chat_reply_text";

  /// Main initializer configuration method setup
  static Future<void> initializeUnifiedNotificationPipeline(
      String userUid, Function(String typedReply) onDirectNotificationReply) async {
    if (kIsWeb) {
      debugPrint("🌐 Running on Web Browser. Skipping native mobile notification service-workers.");
      return;
    }

    // 1. Request Android/iOS system hardware privileges
    await _fcm.requestPermission(alert: true, badge: true, sound: true);

    // 2. Synchronize unique device FCM tokens straight down to Cloud Firestore
    String? fcmToken = await _fcm.getToken();
    if (fcmToken != null) {
      await FirebaseFirestore.instance.collection('cinema_users').doc(userUid).set({
        'fcm_device_token': fcmToken,
        'last_token_sync': DateTime.now().toIso8601String(),
      }, SetOptions(merge: true));
    }

    // 3. Initialize Local Notifications Engine with Action Inputs
    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initSettings = InitializationSettings(android: androidSettings);

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Intercept text inputs submitted straight out of the phone tray keyboard
        if (response.actionId == "action_reply" && response.input != null) {
          final String typedText = response.input!;
          onDirectNotificationReply(typedText);
        }
      },
    );
  }

  /// Triggers the background text inquiry to look like an organic user retention poke
  static Future<void> displayLocalRetentionPing() async {
    // ─── VERSION 22 PASSED: ID AND TITLE ARE POSITIONAL ARGUMENTS IN AndroidNotificationAction ───
    final AndroidNotificationAction replyAction = AndroidNotificationAction(
      'action_reply',
      'Reply from Tray',
      contextual: true,
      showsUserInterface: false,
      inputs: [
        const AndroidNotificationActionInput(
          choices: [],
          allowFreeFormInput: true,
          label: 'Type message...',
        )
      ],
    );

    // ─── VERSION 22 PASSED: CHANNEL ID AND NAME ARE POSITIONAL ARGUMENTS IN AndroidNotificationDetails ───
    final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      channelId,
      'Interactive Chat Channels',
      channelDescription: 'Handles background conversations on local level',
      importance: Importance.max,
      priority: Priority.high,
      actions: <AndroidNotificationAction>[replyAction],
    );

    final NotificationDetails platformDetails = NotificationDetails(android: androidDetails);

    // ─── VERSION 22 FIXED: ALL ARGUMENTS TO .show() MUST BE NAMED PARAMETERS ───
    await _localNotifications.show(
      999,
      "🍿 CineMesh Concierge Lounge",
      "Are you still in the conversation, or should we talk later?",
      platformDetails,
    );
  }
}

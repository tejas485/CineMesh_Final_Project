// lib/dashboard/dashboard_imports.dart
// ─── LINT REPAIR: REMOVED THE LEGACY UNNECESSARY LIBRARY STATEMENT ───

// Core Framework and Platform Libraries
export 'package:flutter/material.dart';
export 'package:flutter/services.dart';
export 'package:firebase_auth/firebase_auth.dart';
export 'package:cloud_firestore/cloud_firestore.dart';
export 'package:url_launcher/url_launcher.dart';
export 'dart:convert';

// Project Component Layer Overlays
export '../components/history_drawer.dart';
export '../components/favorites_drawer.dart';
export '../components/watch_later_drawer.dart';
export '../components/theme_drawer.dart';
export '../components/ui_dialogs.dart';

// Services Layer Utilities
export '../services/network_service.dart';
export '../services/crypto_service.dart';
export '../services/notification_service.dart';

// Core Framework Configurations and App Panels
export '../config/theme_config.dart';
export '../config/firebase_config.dart';
export '../chat_panel.dart';
export '../main.dart';

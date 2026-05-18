import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppBootstrapState {
  const AppBootstrapState({
    required this.preferences,
    required this.firebaseReady,
    this.firebaseApp,
    this.auth,
    this.database,
    this.analytics,
    this.crashlytics,
    this.messaging,
    this.bootstrapError,
  });

  final SharedPreferences preferences;
  final bool firebaseReady;
  final FirebaseApp? firebaseApp;
  final FirebaseAuth? auth;
  final FirebaseDatabase? database;
  final FirebaseAnalytics? analytics;
  final FirebaseCrashlytics? crashlytics;
  final FirebaseMessaging? messaging;
  final Object? bootstrapError;
}

class AppBootstrap {
  static Future<AppBootstrapState> initialize() async {
    final preferences = await SharedPreferences.getInstance();

    try {
      final firebaseApp = await Firebase.initializeApp();
      final analytics = FirebaseAnalytics.instance;
      final crashlytics = FirebaseCrashlytics.instance;

      if (!kIsWeb) {
        FlutterError.onError = crashlytics.recordFlutterFatalError;
        PlatformDispatcher.instance.onError = (error, stack) {
          crashlytics.recordError(error, stack, fatal: true);
          return true;
        };
      }

      return AppBootstrapState(
        preferences: preferences,
        firebaseReady: true,
        firebaseApp: firebaseApp,
        auth: FirebaseAuth.instance,
        database: FirebaseDatabase.instanceFor(app: firebaseApp),
        analytics: analytics,
        crashlytics: crashlytics,
        messaging: FirebaseMessaging.instance,
      );
    } catch (error) {
      return AppBootstrapState(
        preferences: preferences,
        firebaseReady: false,
        bootstrapError: error,
      );
    }
  }
}

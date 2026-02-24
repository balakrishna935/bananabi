import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

class AnalyticsService {
  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  // ─── Expose observer for MaterialApp ───
  static FirebaseAnalyticsObserver get observer =>
      FirebaseAnalyticsObserver(analytics: _analytics);

  // ─── Set user identity after login / splash load ───
  static Future<void> identifyUser({required String userId}) async {
    await _analytics.setUserId(id: userId);
    debugPrint('📊 [ANALYTICS] User identified: $userId');
  }

  // ─── Clear user identity on logout ───
  static Future<void> clearUser() async {
    await _analytics.setUserId(id: null);
    debugPrint('📊 [ANALYTICS] User cleared');
  }

  // ─── Log screen views ───
  static Future<void> logScreen(String screenName) async {
    await _analytics.logScreenView(
      screenName: screenName,
      screenClass: screenName,
    );
    debugPrint('📊 [ANALYTICS] Screen: $screenName');
  }

  // ─── Log custom events ───
  static Future<void> logEvent(
      String name, {
        Map<String, Object>? params,
      }) async {
    try {
      await _analytics.logEvent(name: name, parameters: params);
      debugPrint('📊 [ANALYTICS] Event: $name | $params');
    } catch (e) {
      debugPrint('❌ [ANALYTICS] Error: $name → $e');
    }
  }

  // ─── Set custom user property ───
  static Future<void> setUserProperty({
    required String name,
    required String value,
  }) async {
    await _analytics.setUserProperty(name: name, value: value);
    debugPrint('📊 [ANALYTICS] UserProperty: $name = $value');
  }
}

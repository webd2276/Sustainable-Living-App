import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  return AnalyticsService();
});

class AnalyticsService {
  bool get _enabled => Firebase.apps.isNotEmpty;

  Future<void> logScreenView(String screenName) async {
    if (!_enabled) {
      return;
    }
    await FirebaseAnalytics.instance.logScreenView(screenName: screenName);
  }

  Future<void> logEcoAction(
    String action, {
    Map<String, Object>? params,
  }) async {
    if (!_enabled) {
      return;
    }
    await FirebaseAnalytics.instance.logEvent(
      name: 'eco_action',
      parameters: {'action': action, ...?params},
    );
  }
}

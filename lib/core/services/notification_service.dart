import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

class NotificationService {
  bool get _enabled => Firebase.apps.isNotEmpty;

  Future<void> initialize() async {
    if (!_enabled) {
      return;
    }
    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission();
    await messaging.setAutoInitEnabled(true);
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
  }

  Future<String?> token() {
    if (!_enabled) {
      return Future.value();
    }
    return FirebaseMessaging.instance.getToken();
  }

  void _handleForegroundMessage(RemoteMessage message) {
    // Foreground routing is handled by app-specific notification UI.
  }
}

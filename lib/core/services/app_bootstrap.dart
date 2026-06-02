import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../config/firebase_environment.dart';

final appBootstrapProvider = Provider<AppBootstrap>(
  (ref) => throw StateError('AppBootstrap has not been initialized.'),
);

class AppBootstrap {
  const AppBootstrap({
    required this.firebaseReady,
    required this.cacheBox,
    required this.settingsBox,
  });

  final bool firebaseReady;
  final Box<dynamic> cacheBox;
  final Box<dynamic> settingsBox;

  static Future<AppBootstrap> initialize() async {
    await Hive.initFlutter();
    final cacheBox = await Hive.openBox<dynamic>('app_cache');
    final settingsBox = await Hive.openBox<dynamic>('settings');

    var firebaseReady = Firebase.apps.isNotEmpty;
    if (!firebaseReady && FirebaseEnvironment.isConfigured) {
      try {
        await Firebase.initializeApp(options: FirebaseEnvironment.options);
        firebaseReady = true;
      } catch (error, stackTrace) {
        debugPrint('Firebase initialization skipped: $error\n$stackTrace');
      }
    }
    if (firebaseReady) {
      await _activateAppCheck();
    }

    return AppBootstrap(
      firebaseReady: firebaseReady,
      cacheBox: cacheBox,
      settingsBox: settingsBox,
    );
  }

  static Future<void> _activateAppCheck() async {
    if (!kIsWeb) {
      return;
    }

    try {
      await FirebaseAppCheck.instance.activate(
        providerWeb: ReCaptchaV3Provider(FirebaseEnvironment.recaptchaSiteKey),
      );
    } catch (error, stackTrace) {
      debugPrint('Firebase App Check activation skipped: $error\n$stackTrace');
    }
  }
}

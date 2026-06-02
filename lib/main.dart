import 'dart:async' show Future, runZonedGuarded;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/sustainable_living_app.dart';
import 'core/services/app_bootstrap.dart';

Future<void> main() async {
  await runZonedGuarded<Future<void>>(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      final bootstrap = await AppBootstrap.initialize();

      FlutterError.onError = (details) {
        FlutterError.presentError(details);
        if (bootstrap.firebaseReady && !kIsWeb) {
          if (_isNonFatalFlutterWidgetError(details)) {
            FirebaseCrashlytics.instance.recordFlutterError(details);
          } else {
            FirebaseCrashlytics.instance.recordFlutterFatalError(details);
          }
        }
      };

      runApp(
        ProviderScope(
          overrides: [appBootstrapProvider.overrideWithValue(bootstrap)],
          child: const SustainableLivingApp(),
        ),
      );
    },
    (error, stackTrace) {
      if (Firebase.apps.isNotEmpty && !kIsWeb) {
        FirebaseCrashlytics.instance.recordError(
          error,
          stackTrace,
          fatal: true,
        );
      }
    },
  );
}

bool _isNonFatalFlutterWidgetError(FlutterErrorDetails details) {
  final exception = details.exceptionAsString();
  return exception.contains('A RenderFlex overflowed') ||
      exception.contains('Multiple widgets used the same GlobalKey');
}

import 'package:firebase_core/firebase_core.dart';

import '../firebase_options.dart';

class FirebaseEnvironment {
  const FirebaseEnvironment._();

  static const recaptchaSiteKey = '6Lfw0gctAAAAAN3T8HKtIN5ivciMf78NS5pJ4h3Q';

  static bool get isConfigured => true;

  static FirebaseOptions get options => DefaultFirebaseOptions.currentPlatform;
}

import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/cache/cache_service.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/security/secure_storage_service.dart';
import '../domain/app_user.dart';
import '../domain/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return FirebaseBackedAuthRepository(
    cache: ref.watch(cacheServiceProvider),
    secureStorage: ref.watch(secureStorageProvider),
  );
});

class FirebaseBackedAuthRepository implements AuthRepository {
  FirebaseBackedAuthRepository({
    required CacheService cache,
    required SecureStorageService secureStorage,
  }) : _cache = cache,
       _secureStorage = secureStorage;

  static const _sessionKey = 'auth_session';
  static const _tokenKey = 'auth_token';
  static const _googleServerClientId =
      '624949011845-sa1o389hci2g5epbr5b08mt92iou19hk.apps.googleusercontent.com';

  final CacheService _cache;
  final SecureStorageService _secureStorage;
  Future<void>? _googleSignInInitialization;

  bool get _firebaseReady => Firebase.apps.isNotEmpty;

  @override
  Future<AppUser?> restoreSession() async {
    if (_firebaseReady) {
      final currentUser = firebase_auth.FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        final token = await currentUser.getIdToken();
        if (token != null) {
          await _secureStorage.write(_tokenKey, token);
        }
        return _mapFirebaseUser(currentUser);
      }
    }

    final cached = _cache.read<Map<dynamic, dynamic>>(_sessionKey);
    return cached == null ? null : AppUser.fromJson(cached);
  }

  @override
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (!_firebaseReady) {
      throw const AppException(
        code: 'firebase_not_configured',
        message: 'Firebase Auth is not configured for this build.',
      );
    }

    try {
      final credential = await firebase_auth.FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);
      final user = credential.user;
      if (user == null) {
        throw const AppException(
          code: 'missing_user',
          message: 'Authentication did not return a user.',
        );
      }
      final appUser = _mapFirebaseUser(user);
      await _persistSession(appUser, firebaseUser: user);
      return appUser;
    } on firebase_auth.FirebaseAuthException catch (error) {
      throw AppException(
        code: error.code,
        message: _messageForFirebaseAuthError(
          error,
          fallback: 'Sign in failed. Please try again.',
        ),
        cause: error,
      );
    }
  }

  @override
  Future<AppUser> createAccount({
    required String name,
    required String email,
    required String password,
  }) async {
    if (!_firebaseReady) {
      throw const AppException(
        code: 'firebase_not_configured',
        message: 'Firebase Auth is not configured for this build.',
      );
    }

    try {
      final credential = await firebase_auth.FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);
      final user = credential.user;
      if (user == null) {
        throw const AppException(
          code: 'missing_user',
          message: 'Account creation did not return a user.',
        );
      }
      await user.updateDisplayName(name);
      await user.sendEmailVerification();
      final appUser = _mapFirebaseUser(user).copyWith(displayName: name);
      await _persistSession(appUser, firebaseUser: user);
      return appUser;
    } on firebase_auth.FirebaseAuthException catch (error) {
      throw AppException(
        code: error.code,
        message: _messageForFirebaseAuthError(
          error,
          fallback: 'Account creation failed. Please try again.',
        ),
        cause: error,
      );
    }
  }

  @override
  Future<AppUser> signInWithGoogle() async {
    if (!_firebaseReady) {
      throw const AppException(
        code: 'firebase_not_configured',
        message: 'Firebase Auth is not configured for this build.',
      );
    }

    try {
      await _ensureGoogleSignInInitialized();
      if (!GoogleSignIn.instance.supportsAuthenticate()) {
        throw const AppException(
          code: 'google_sign_in_unsupported',
          message: 'Google sign-in is not supported on this platform.',
        );
      }

      final googleUser = await GoogleSignIn.instance.authenticate();
      final googleAuth = googleUser.authentication;
      final idToken = googleAuth.idToken;
      if (idToken == null) {
        throw const AppException(
          code: 'missing_google_id_token',
          message: 'Google sign-in did not return an ID token.',
        );
      }

      final credential = firebase_auth.GoogleAuthProvider.credential(
        idToken: idToken,
      );
      final userCredential = await firebase_auth.FirebaseAuth.instance
          .signInWithCredential(credential);
      final firebaseUser = userCredential.user;
      if (firebaseUser == null) {
        throw const AppException(
          code: 'missing_user',
          message: 'Google sign-in did not return a user.',
        );
      }

      final appUser = _mapFirebaseUser(firebaseUser);
      await _persistSession(appUser, firebaseUser: firebaseUser);
      return appUser;
    } on GoogleSignInException catch (error) {
      throw AppException(
        code: error.code.name,
        message: _messageForGoogleSignInError(error),
        cause: error,
      );
    } on firebase_auth.FirebaseAuthException catch (error) {
      throw AppException(
        code: error.code,
        message: _messageForFirebaseAuthError(
          error,
          fallback: 'Google sign-in failed. Please try again.',
        ),
        cause: error,
      );
    } on PlatformException catch (error) {
      throw AppException(
        code: error.code,
        message: _messageForPlatformError(
          error,
          fallback: 'Google sign-in failed. Please try again.',
        ),
        cause: error,
      );
    }
  }

  @override
  Future<AppUser> continueAsGuest() async {
    AppUser user;
    if (_firebaseReady) {
      try {
        final credential = await firebase_auth.FirebaseAuth.instance
            .signInAnonymously();
        final firebaseUser = credential.user;
        if (firebaseUser == null) {
          throw const AppException(
            code: 'missing_user',
            message: 'Guest sign in did not return a user.',
          );
        }
        user = _mapFirebaseUser(firebaseUser).copyWith(isGuest: true);
      } on firebase_auth.FirebaseAuthException catch (error) {
        debugPrint(
          'Anonymous sign-in failed: ${error.code} - ${error.message}',
        );
        user = AppUser(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          email: '',
          displayName: 'Eco Explorer',
          isEmailVerified: false,
          isGuest: true,
        );
      }
    } else {
      user = AppUser(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        email: '',
        displayName: 'Eco Explorer',
        isEmailVerified: false,
        isGuest: true,
      );
    }

    await _cache.write(_sessionKey, user.toJson());
    await _secureStorage.write(_tokenKey, 'local-guest-session-${user.id}');
    return user;
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    if (!_firebaseReady) {
      throw const AppException(
        code: 'firebase_not_configured',
        message: 'Firebase Auth is not configured for this build.',
      );
    }
    await firebase_auth.FirebaseAuth.instance.sendPasswordResetEmail(
      email: email,
    );
  }

  @override
  Future<void> sendEmailVerification() async {
    final user = firebase_auth.FirebaseAuth.instance.currentUser;
    await user?.sendEmailVerification();
  }

  @override
  Future<void> verifyOtp(String code) async {
    if (code.trim().length < 6) {
      throw const AppException(
        code: 'invalid_otp',
        message: 'Enter the 6 digit verification code.',
      );
    }
  }

  @override
  Future<void> signOut() async {
    if (_firebaseReady) {
      await firebase_auth.FirebaseAuth.instance.signOut();
    }
    try {
      await _ensureGoogleSignInInitialized();
      await GoogleSignIn.instance.signOut();
    } on GoogleSignInException catch (_) {
      // Google sign-in can fail to initialize when Firebase OAuth config is
      // missing; Firebase sign-out above is the important part.
    }
    await _cache.invalidate(_sessionKey);
    await _secureStorage.delete(_tokenKey);
  }

  Future<void> _ensureGoogleSignInInitialized() {
    return _googleSignInInitialization ??= GoogleSignIn.instance.initialize(
      serverClientId: _googleServerClientId,
    );
  }

  Future<void> _persistSession(
    AppUser appUser, {
    firebase_auth.User? firebaseUser,
  }) async {
    try {
      final token = await firebaseUser?.getIdToken();
      if (token != null) {
        await _secureStorage.write(_tokenKey, token);
      }
      await _cache.write(_sessionKey, appUser.toJson());
    } catch (error, stackTrace) {
      debugPrint('Session persistence skipped: $error\n$stackTrace');
    }
  }

  AppUser _mapFirebaseUser(firebase_auth.User user) {
    return AppUser(
      id: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? 'Eco Explorer',
      isEmailVerified: user.emailVerified,
      isGuest: user.isAnonymous,
    );
  }

  String _messageForFirebaseAuthError(
    firebase_auth.FirebaseAuthException error, {
    required String fallback,
  }) {
    final rawMessage = error.message ?? '';
    if (error.code == 'configuration-not-found' ||
        rawMessage.contains('CONFIGURATION_NOT_FOUND')) {
      return 'Firebase Auth is not configured for this Android app. Enable the sign-in provider in Firebase and download the updated google-services.json.';
    }
    if (error.code == 'email-already-in-use') {
      return 'This email is already registered. Please sign in instead.';
    }
    if (error.code == 'invalid-credential' || error.code == 'wrong-password') {
      return 'The email or password is incorrect.';
    }
    if (error.code == 'user-not-found') {
      return 'No account was found for this email.';
    }
    if (error.code == 'weak-password') {
      return 'Please use a stronger password.';
    }
    return rawMessage.isEmpty ? fallback : rawMessage;
  }

  String _messageForPlatformError(
    PlatformException error, {
    required String fallback,
  }) {
    final details = error.details?.toString() ?? '';
    final rawMessage = error.message ?? '';
    final combined = '$rawMessage $details';
    if (error.code == 'sign_in_failed' ||
        combined.contains('ApiException: 10') ||
        combined.contains('DEVELOPER_ERROR')) {
      return 'Google sign-in is not configured for this Android app. Add this app SHA-1/SHA-256 in Firebase, enable Google provider, then download the updated google-services.json.';
    }
    if (combined.contains('network') || combined.contains('Network')) {
      return 'Network error. Please check your internet connection and try again.';
    }
    return rawMessage.isEmpty ? fallback : rawMessage;
  }

  String _messageForGoogleSignInError(GoogleSignInException error) {
    return switch (error.code) {
      GoogleSignInExceptionCode.canceled => 'Google sign-in was canceled.',
      GoogleSignInExceptionCode.clientConfigurationError ||
      GoogleSignInExceptionCode.providerConfigurationError =>
        'Google sign-in is not configured for this Android app. Add SHA-1/SHA-256 in Firebase, enable Google provider, and download the updated google-services.json.',
      _ => error.description ?? 'Google sign-in failed. Please try again.',
    };
  }
}

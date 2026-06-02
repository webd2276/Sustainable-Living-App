import 'app_user.dart';

abstract interface class AuthRepository {
  Future<AppUser?> restoreSession();

  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  });

  Future<AppUser> createAccount({
    required String name,
    required String email,
    required String password,
  });

  Future<AppUser> signInWithGoogle();

  Future<AppUser> continueAsGuest();

  Future<void> sendPasswordReset(String email);

  Future<void> sendEmailVerification();

  Future<void> verifyOtp(String code);

  Future<void> signOut();
}

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../data/auth_repository_impl.dart';
import '../domain/app_user.dart';
import '../domain/auth_repository.dart';

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

class AuthState extends Equatable {
  const AuthState({
    this.user,
    this.isLoading = false,
    this.isRestoring = true,
    this.errorMessage,
  });

  final AppUser? user;
  final bool isLoading;
  final bool isRestoring;
  final String? errorMessage;

  AuthState copyWith({
    AppUser? user,
    bool? clearUser,
    bool? isLoading,
    bool? isRestoring,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      user: clearUser == true ? null : user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      isRestoring: isRestoring ?? this.isRestoring,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [user, isLoading, isRestoring, errorMessage];
}

class AuthController extends Notifier<AuthState> {
  late AuthRepository _repository;
  bool _restoreStarted = false;

  @override
  AuthState build() {
    _repository = ref.watch(authRepositoryProvider);
    if (!_restoreStarted) {
      _restoreStarted = true;
      Future<void>.microtask(restoreSession);
    }
    return const AuthState();
  }

  Future<void> restoreSession() async {
    try {
      final user = await _repository.restoreSession();
      state = state.copyWith(user: user, isRestoring: false, clearError: true);
    } catch (_) {
      state = state.copyWith(isRestoring: false, clearUser: true);
    }
  }

  Future<void> signIn(String email, String password) async {
    await _run(
      () => _repository.signInWithEmail(email: email, password: password),
    );
  }

  Future<void> register(String name, String email, String password) async {
    await _run(
      () => _repository.createAccount(
        name: name,
        email: email,
        password: password,
      ),
    );
  }

  Future<void> signInWithGoogle() async {
    await _run(_repository.signInWithGoogle);
  }

  Future<void> continueAsGuest() async {
    await _run(_repository.continueAsGuest);
  }

  Future<void> resetPassword(String email) async {
    await _runVoid(() => _repository.sendPasswordReset(email));
  }

  Future<void> verifyOtp(String code) async {
    await _runVoid(() => _repository.verifyOtp(code));
  }

  Future<void> signOut() async {
    state = state.copyWith(isLoading: true, clearError: true);
    await _repository.signOut();
    state = state.copyWith(
      clearUser: true,
      isLoading: false,
      isRestoring: false,
      clearError: true,
    );
  }

  Future<void> _run(Future<AppUser> Function() action) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await action();
      state = state.copyWith(
        user: user,
        isLoading: false,
        isRestoring: false,
        clearError: true,
      );
    } catch (error, stackTrace) {
      debugPrint('Auth action failed: $error\n$stackTrace');
      if (_isSilentAuthCancellation(error)) {
        state = state.copyWith(isLoading: false, clearError: true);
        return;
      }
      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFor(error),
      );
    }
  }

  Future<void> _runVoid(Future<void> Function() action) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await action();
      state = state.copyWith(isLoading: false, clearError: true);
    } catch (error, stackTrace) {
      debugPrint('Auth action failed: $error\n$stackTrace');
      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFor(error),
      );
    }
  }

  String _messageFor(Object error) {
    return switch (error) {
      AppException(message: final message) => message,
      PlatformException(message: final message) when message != null => message,
      _ => 'We could not complete that request. Please try again.',
    };
  }

  bool _isSilentAuthCancellation(Object error) {
    if (error is! AppException) {
      return false;
    }
    final code = error.code.toLowerCase();
    final message = error.message.toLowerCase();
    return code.contains('cancel') ||
        message.contains('cancelled') ||
        message.contains('canceled');
  }
}

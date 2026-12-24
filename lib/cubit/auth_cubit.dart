import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/firebase_service.dart';

enum AuthStatus {
  signedOut,
  loading,
  signedIn,
  failure,
}

class AuthState {
  final AuthStatus status;
  final User? user;
  final String? error;

  const AuthState(
    this.status, {
    this.user,
    this.error,
  });
}

class AuthCubit extends Cubit<AuthState> {
  final FirebaseService service;

  late final StreamSubscription<User?> _subscription;

  bool _busy = false;

  AuthCubit(this.service) : super(const AuthState(AuthStatus.signedOut)) {
    _subscription = service.userChanges.listen((user) {
      if (_busy || isClosed) return;

      emit(
        AuthState(
          user == null ? AuthStatus.signedOut : AuthStatus.signedIn,
          user: user,
        ),
      );
    });
  }

  Future<void> signIn(
    String email,
    String password,
  ) {
    return _run(
      () => service.signIn(email, password),
    );
  }

  Future<void> register(
    String email,
    String password, {
    required String name,
    required String phone,
  }) {
    return _run(
      () => service.register(
        email,
        password,
        name: name,
        phone: phone,
      ),
    );
  }

  Future<void> resetPassword(String email) async {
    if (_busy) return;

    _busy = true;

    emit(
      AuthState(
        AuthStatus.loading,
        user: state.user,
      ),
    );

    try {
      await service.auth.sendPasswordResetEmail(
        email: email.trim(),
      );

      if (!isClosed) {
        emit(
          const AuthState(AuthStatus.signedOut),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (!isClosed) {
        emit(
          AuthState(
            AuthStatus.failure,
            error: _authError(e),
          ),
        );
      }
    } catch (e) {
      if (!isClosed) {
        emit(
          AuthState(
            AuthStatus.failure,
            error: e.toString(),
          ),
        );
      }
    } finally {
      _busy = false;
    }
  }

  Future<void> signOut() async {
    if (_busy) return;

    _busy = true;

    emit(
      AuthState(
        AuthStatus.loading,
        user: state.user,
      ),
    );

    try {
      await service.signOut();

      if (!isClosed) {
        emit(
          const AuthState(AuthStatus.signedOut),
        );
      }
    } catch (e) {
      if (!isClosed) {
        emit(
          AuthState(
            AuthStatus.failure,
            error: e.toString(),
          ),
        );
      }
    } finally {
      _busy = false;
    }
  }

  Future<void> _run(
    Future<UserCredential> Function() action,
  ) async {
    if (_busy) return;

    _busy = true;

    emit(
      AuthState(
        AuthStatus.loading,
        user: state.user,
      ),
    );

    try {
      final result = await action();

      if (!isClosed) {
        emit(
          AuthState(
            AuthStatus.signedIn,
            user: result.user,
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (!isClosed) {
        emit(
          AuthState(
            AuthStatus.failure,
            error: _authError(e),
          ),
        );
      }
    } catch (e) {
      if (!isClosed) {
        emit(
          AuthState(
            AuthStatus.failure,
            error: e.toString(),
          ),
        );
      }
    } finally {
      _busy = false;
    }
  }

  String _authError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'Пользователь с таким email не найден';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Неверный email или пароль';
      case 'email-already-in-use':
        return 'Этот email уже зарегистрирован';
      case 'weak-password':
        return 'Пароль слишком простой';
      case 'invalid-email':
        return 'Неверный формат email';
      case 'too-many-requests':
        return 'Слишком много попыток. Попробуйте позже';
      case 'network-request-failed':
        return 'Ошибка подключения к интернету';
      default:
        return e.message ?? e.code;
    }
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}

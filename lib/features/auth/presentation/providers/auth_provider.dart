import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../data/auth_repository.dart';

class AuthState {
  const AuthState({
    this.isLoggedIn = false,
    this.isLoading = false,
    this.user,
    this.errorMessage,
  });

  final bool isLoggedIn;
  final bool isLoading;
  final AuthUser? user;
  final String? errorMessage;

  String? get email => user?.email;
  String? get role => user?.role;
  int? get groupId => user?.groupId;

  AuthState copyWith({
    bool? isLoggedIn,
    bool? isLoading,
    AuthUser? user,
    String? errorMessage,
    bool clearError = false,
    bool clearUser = false,
  }) {
    return AuthState(
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      isLoading: isLoading ?? this.isLoading,
      user: clearUser ? null : (user ?? this.user),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  bool _initialized = false;

  @override
  AuthState build() {
    final signal = ref.watch(unauthorizedSignalProvider);
    void onUnauthorized() {
      if (state.isLoggedIn) {
        state = const AuthState(
          errorMessage: 'Sesi login telah berakhir. Silakan masuk kembali.',
        );
      }
    }

    signal.addListener(onUnauthorized);
    ref.onDispose(() => signal.removeListener(onUnauthorized));

    if (!_initialized) {
      _initialized = true;
      Future.microtask(_restoreSession);
    }

    return const AuthState();
  }

  Future<void> _restoreSession() async {
    final repo = ref.read(authRepositoryProvider);
    final token = await repo.readSavedToken();
    if (token == null || token.isEmpty) return;

    try {
      final user = await repo.fetchMe();
      state = AuthState(isLoggedIn: true, user: user);
    } catch (_) {
      await repo.logout();
      state = const AuthState();
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await ref.read(authRepositoryProvider).login(
        email: email,
        password: password,
      );
      state = AuthState(isLoggedIn: true, user: user);
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Gagal masuk. Periksa koneksi lalu coba lagi.',
      );
      return false;
    }
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = const AuthState();
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

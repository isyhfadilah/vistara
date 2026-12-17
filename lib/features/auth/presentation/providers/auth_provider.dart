import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthState {
  const AuthState({
    this.isLoggedIn = false,
    this.email,
  });

  final bool isLoggedIn;
  final String? email;

  AuthState copyWith({
    bool? isLoggedIn,
    String? email,
  }) {
    return AuthState(
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      email: email ?? this.email,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState();

  void login({required String email}) {
    final trimmed = email.trim();
    state = AuthState(
      isLoggedIn: true,
      email: trimmed.isEmpty ? 'user4@community.test' : trimmed,
    );
  }

  void logout() {
    state = const AuthState();
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

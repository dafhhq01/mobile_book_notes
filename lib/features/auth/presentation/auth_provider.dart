import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/token_storage.dart';
import '../data/auth_repository.dart';
import '../domain/auth_models.dart';

class AuthState {
  final AuthSession? session;
  final String? noticeMessage;

  const AuthState({this.session, this.noticeMessage});

  bool get isAuthenticated => session != null;
}

class AuthNotifier extends AsyncNotifier<AuthState> {
  @override
  Future<AuthState> build() async {
    final tokenStorage = ref.read(tokenStorageProvider);
    final accessToken = await tokenStorage.getAccessToken();
    final email = await tokenStorage.getUserEmail();

    if (accessToken != null &&
        accessToken.isNotEmpty &&
        email != null &&
        email.isNotEmpty) {
      return AuthState(
        session: AuthSession(accessToken: accessToken, email: email),
      );
    }

    return const AuthState();
  }

  Future<void> login({required String email, required String password}) async {
    final repository = ref.read(authRepositoryProvider);
    final tokenStorage = ref.read(tokenStorageProvider);

    final response = await repository.login(
      LoginRequest(email: email.trim(), password: password),
    );
    final loginData = response.data!;

    await tokenStorage.saveSession(
      accessToken: loginData.accessToken,
      email: email.trim(),
    );

    state = AsyncData(
      AuthState(
        session: AuthSession(
          accessToken: loginData.accessToken,
          email: email.trim(),
        ),
      ),
    );
  }

  Future<void> logout() async {
    await ref.read(tokenStorageProvider).clearSession();
    state = const AsyncData(AuthState(noticeMessage: 'Anda telah keluar.'));
  }

  void handleSessionExpired(String message) {
    state = AsyncData(AuthState(noticeMessage: message));
  }
}

// Non-autoDispose karena status auth bersifat global lintas seluruh halaman.
final authProvider = AsyncNotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../data/auth_repository.dart';
import '../domain/app_user.dart';

/// Estado da sessão do app.
sealed class AuthState {
  const AuthState();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class Authenticated extends AuthState {
  const Authenticated(this.user);
  final AppUser user;
}

class Unauthenticated extends AuthState {
  const Unauthenticated();
}

/// Controla login, cadastro, logout e reidratação da sessão.
class AuthController extends Notifier<AuthState> {
  AuthRepository get _repo => ref.read(authRepositoryProvider);

  @override
  AuthState build() {
    // Dispara a checagem inicial sem bloquear a construção.
    _bootstrap();
    return const AuthLoading();
  }

  Future<void> _bootstrap() async {
    final user = await _repo.currentUser();
    state = user != null ? Authenticated(user) : const Unauthenticated();
    if (user != null) _registerPush();
  }

  /// Retorna o usuário logado; lança ApiException em caso de erro.
  Future<AppUser> login({required String cpf, required String password}) async {
    final user = await _repo.login(cpf: cpf, password: password);
    state = Authenticated(user);
    _registerPush();
    return user;
  }

  /// Registra o dispositivo para push só depois de haver sessão (Bearer).
  void _registerPush() {
    ref.read(pushServiceProvider).registerForUser();
  }

  Future<void> register({
    required String name,
    required String email,
    required String cpf,
    required String password,
    String type = 'PACIENTE',
    String? phone,
    DateTime? birthDate,
    int? grupoId,
  }) async {
    await _repo.register(
      name: name,
      email: email,
      cpf: cpf,
      password: password,
      type: type,
      phone: phone,
      birthDate: birthDate,
      grupoId: grupoId,
    );
    // Após cadastrar, já autentica.
    await login(cpf: cpf, password: password);
  }

  /// Atualiza o perfil e reflete o novo usuário no estado.
  Future<void> updateProfile(Map<String, dynamic> data) async {
    final updated = await _repo.updateProfile(data);
    state = Authenticated(updated);
  }

  Future<void> logout() async {
    await _repo.logout();
    state = const Unauthenticated();
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);

/// Atalho para o usuário atual (ou null).
final currentUserProvider = Provider<AppUser?>((ref) {
  final s = ref.watch(authControllerProvider);
  return s is Authenticated ? s.user : null;
});

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers.dart';
import '../../../core/storage/token_store.dart';
import '../domain/app_user.dart';
import '../domain/grupo.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    ref.watch(dioProvider),
    ref.watch(tokenStoreProvider),
  ),
);

/// Fala com o módulo `auth` do backend NestJS.
///
/// Fluxo mobile:
///   POST /auth/login    { cpf, password }  -> { access_token, user }
///   POST /auth/register { name, email, cpf, password }
class AuthRepository {
  AuthRepository(this._dio, this._tokenStore);

  final Dio _dio;
  final TokenStore _tokenStore;

  /// Login por CPF (11 dígitos, só números) + senha. Persiste o token.
  Future<AppUser> login({required String cpf, required String password}) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {'cpf': _digits(cpf), 'password': password},
      );
      final data = res.data ?? const {};
      final token = data['access_token'] as String?;
      if (token == null || token.isEmpty) {
        throw ApiException('Resposta de login inválida do servidor.');
      }
      await _tokenStore.saveAccessToken(token);
      final userMap = (data['user'] as Map).cast<String, dynamic>();
      await _tokenStore.saveUserJson(jsonEncode(userMap));
      return AppUser.fromJson(userMap);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Lista os grupos (unidades de saúde) disponíveis para cadastro.
  Future<List<Grupo>> fetchGrupos() async {
    try {
      final res = await _dio.get<List<dynamic>>('/auth/grupos');
      return (res.data ?? [])
          .cast<Map<String, dynamic>>()
          .map(Grupo.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Auto-cadastro (paciente ou profissional). `type` = `PACIENTE`|`MEDICO`.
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
    try {
      await _dio.post<Map<String, dynamic>>(
        '/auth/register',
        data: {
          'name': name,
          'email': email,
          'cpf': _digits(cpf),
          'password': password,
          'type': type,
          'autoCadastro': true,
          if (phone != null && phone.isNotEmpty) 'phone': phone,
          if (birthDate != null)
            'birthDate': birthDate.toUtc().toIso8601String(),
          if (grupoId != null) 'grupoId': grupoId,
        },
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Solicita recuperação de senha por e-mail.
  Future<void> forgotPassword(String email) async {
    try {
      await _dio.post('/auth/forgot-password', data: {'email': email});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Reidrata a sessão ao abrir o app: valida o token e devolve o perfil
  /// em cache. Se o token estiver inválido/expirado, limpa a sessão.
  Future<AppUser?> currentUser() async {
    final token = await _tokenStore.readAccessToken();
    final userJson = await _tokenStore.readUserJson();
    if (token == null || token.isEmpty || userJson == null) return null;
    try {
      await _dio.post('/auth/validate', data: {'token': token});
      final map = (jsonDecode(userJson) as Map).cast<String, dynamic>();
      return AppUser.fromJson(map);
    } on DioException {
      await _tokenStore.clear();
      return null;
    }
  }

  /// Atualiza o perfil (`PATCH /auth/profile`) e reidrata o cache local.
  /// Aceita os campos do DTO real (name, email, phone, cep, crm, etc.).
  Future<AppUser> updateProfile(Map<String, dynamic> data) async {
    try {
      final res = await _dio.patch<Map<String, dynamic>>(
        '/auth/profile',
        data: data,
      );
      final body = res.data ?? const {};
      final userMap = (body['user'] is Map ? body['user'] as Map : body)
          .cast<String, dynamic>();
      await _tokenStore.saveUserJson(jsonEncode(userMap));
      return AppUser.fromJson(userMap);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> logout() => _tokenStore.clear();

  String _digits(String v) => v.replaceAll(RegExp(r'\D'), '');
}

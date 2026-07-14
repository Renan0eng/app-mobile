import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Guarda o access token JWT do app com segurança (Keychain/Keystore).
///
/// O backend mobile (`POST /auth/login`) devolve `access_token` no corpo.
/// Nada de conteúdo clínico é persistido aqui — apenas o token de sessão.
class TokenStore {
  TokenStore([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  final FlutterSecureStorage _storage;

  static const _kAccessToken = 'pvai.access_token';
  static const _kUserJson = 'pvai.user_json';

  Future<String?> readAccessToken() => _storage.read(key: _kAccessToken);

  Future<void> saveAccessToken(String token) =>
      _storage.write(key: _kAccessToken, value: token);

  /// Perfil do usuário logado (JSON) — usado para reidratar a sessão ao abrir
  /// o app, já que o endpoint mobile não expõe um `GET /me` via Bearer.
  Future<String?> readUserJson() => _storage.read(key: _kUserJson);

  Future<void> saveUserJson(String json) =>
      _storage.write(key: _kUserJson, value: json);

  Future<void> clear() async {
    await _storage.delete(key: _kAccessToken);
    await _storage.delete(key: _kUserJson);
  }
}

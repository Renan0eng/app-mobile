import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../storage/token_store.dart';

/// Cliente HTTP único do app.
///
/// Injeta o header `Authorization: Bearer <access_token>` — o mesmo esquema
/// aceito pelo guard global do backend (MenuPermissionGuard) para requisições
/// vindas do app mobile.
class DioClient {
  DioClient(this._tokenStore) {
    dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 20),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Rotas públicas não precisam de token.
          final isAuthPublic = options.path.startsWith('/auth/login') ||
              options.path.startsWith('/auth/register') ||
              options.path.startsWith('/auth/forgot-password') ||
              options.path.startsWith('/auth/reset-password');
          if (!isAuthPublic) {
            final token = await _tokenStore.readAccessToken();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          handler.next(options);
        },
        onError: (e, handler) async {
          // Sessão expirada/ inválida: limpa o token para forçar novo login.
          if (e.response?.statusCode == 401) {
            await _tokenStore.clear();
          }
          handler.next(e);
        },
      ),
    );
  }

  final TokenStore _tokenStore;
  late final Dio dio;
}

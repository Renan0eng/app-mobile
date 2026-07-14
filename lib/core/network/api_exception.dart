import 'package:dio/dio.dart';

/// Erro de API normalizado, com a mensagem em português vinda do NestJS.
class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  /// Extrai a mensagem do corpo padrão do Nest: `{ message: string | string[] }`.
  factory ApiException.fromDio(DioException e) {
    final res = e.response;
    final status = res?.statusCode;
    final data = res?.data;

    String message = 'Não foi possível concluir. Tente novamente.';
    if (data is Map && data['message'] != null) {
      final m = data['message'];
      message = m is List ? m.join('\n') : m.toString();
    } else if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      message = 'Sem conexão com o servidor. Verifique sua internet.';
    }
    return ApiException(message, statusCode: status);
  }

  @override
  String toString() => message;
}

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/response_utils.dart';
import '../../../core/providers.dart';
import '../domain/exam_request.dart';

final examsRepositoryProvider = Provider<ExamsRepository>(
  (ref) => ExamsRepository(ref.watch(dioProvider)),
);

/// Cliente fino de `/exam-requests` (lado paciente).
class ExamsRepository {
  ExamsRepository(this._dio);

  final Dio _dio;

  /// Exames solicitados a mim, opcionalmente do retorno [appointmentId].
  Future<List<ExamRequest>> mine({String? appointmentId, String? status}) async {
    try {
      final res = await _dio.get(
        '/exam-requests/mine',
        queryParameters: {
          if (appointmentId != null) 'appointmentId': appointmentId,
          if (status != null) 'status': status,
        },
      );
      final items = asJsonList(res.data).map(ExamRequest.fromJson).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return items;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Médico solicita um ou mais exames ao paciente — `POST /exam-requests`.
  /// Pode vincular ao atendimento de origem e ao retorno onde os resultados
  /// devem ser entregues.
  Future<void> requestExams({
    required String patientId,
    required List<ExamItemDraft> items,
    String? attendanceId,
    String? appointmentId,
  }) async {
    try {
      await _dio.post('/exam-requests', data: {
        'patientId': patientId,
        if (attendanceId != null) 'attendanceId': attendanceId,
        if (appointmentId != null) 'appointmentId': appointmentId,
        'items': items
            .map((e) => {
                  'name': e.name,
                  if (e.instructions != null && e.instructions!.isNotEmpty)
                    'instructions': e.instructions,
                })
            .toList(),
      });
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Envia o resultado (URL do arquivo já enviado ao storage) de um exame.
  Future<void> sendResult({
    required String examRequestId,
    required String resultUrl,
    String? resultFileName,
  }) async {
    try {
      await _dio.post(
        '/exam-requests/$examRequestId/result',
        data: {
          'resultUrl': resultUrl,
          if (resultFileName != null) 'resultFileName': resultFileName,
        },
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Envia o arquivo do resultado por multipart na própria rota de resultado.
  ///
  /// PONTO DE INTEGRAÇÃO: a rota documentada aceita `resultUrl` (arquivo já no
  /// storage). Este método sobe o arquivo direto (campo `file`), padrão comum
  /// com FileInterceptor no NestJS. Se o backend exigir upload separado + URL,
  /// trocar apenas este método por: upload → obter URL → [sendResult].
  Future<void> sendResultFile({
    required String examRequestId,
    required String filePath,
    required String fileName,
  }) async {
    try {
      final form = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath, filename: fileName),
        'resultFileName': fileName,
      });
      await _dio.post('/exam-requests/$examRequestId/result', data: form);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}

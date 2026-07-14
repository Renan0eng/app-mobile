import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/response_utils.dart';
import '../../../core/providers.dart';
import '../domain/pain_form.dart';

final formsRepositoryProvider = Provider<FormsRepository>(
  (ref) => FormsRepository(ref.watch(dioProvider)),
);

/// Cliente fino de `/forms` (lado paciente).
class FormsRepository {
  FormsRepository(this._dio);

  final Dio _dio;

  /// Formulários atribuídos a mim.
  Future<List<FormSummary>> myForms() async {
    try {
      final res = await _dio.get('/forms/user/my');
      return asJsonList(res.data).map(FormSummary.fromJson).toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Estrutura (perguntas) de um formulário.
  Future<PainForm> getForm(String id) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/forms/$id');
      return PainForm.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Nível de dor mais recente do paciente — extrai o valor de escala (0–10)
  /// da resposta mais recente. Retorna null se não houver registro.
  /// Best-effort: tolera formas diferentes do JSON de resposta.
  Future<int?> latestPainLevel() async {
    final forms = await myForms();
    final answered = forms.where((f) => f.answered && f.responseId != null);
    for (final f in answered) {
      try {
        final res = await _dio.get('/forms/${f.id}/responses/${f.responseId}');
        final level = _extractScale(res.data);
        if (level != null) return level;
      } on DioException {
        // tenta a próxima resposta
      }
    }
    return null;
  }

  /// Procura um valor numérico de 0–10 (escala de dor) no corpo da resposta.
  int? _extractScale(dynamic data) {
    final answers = switch (data) {
      Map m when m['answers'] is List => m['answers'] as List,
      List l => l,
      _ => const [],
    };
    for (final a in answers) {
      if (a is! Map) continue;
      final type = (a['type'] ?? a['question']?['type'])?.toString().toUpperCase();
      final raw = a['value'] ?? a['answer'];
      final n = raw is num ? raw : num.tryParse(raw?.toString() ?? '');
      if (n == null) continue;
      final v = n.round();
      final isScale = type == 'MULTIPLE_CHOICE' || type == 'SCALE' || type == 'RANGE' || type == 'SLIDER';
      if (isScale && v >= 0 && v <= 10) return v;
    }
    // fallback: primeiro numérico plausível de 0–10
    for (final a in answers) {
      if (a is! Map) continue;
      final raw = a['value'] ?? a['answer'];
      final n = raw is num ? raw : num.tryParse(raw?.toString() ?? '');
      if (n != null && n >= 0 && n <= 10) return n.round();
    }
    return null;
  }

  /// Envia as respostas de um formulário.
  ///
  /// [answers] mapeia `questionId -> valor` (String, num, bool ou List). O
  /// corpo segue o formato `{ answers: [{ questionId, value }] }` — se o DTO
  /// real divergir, ajustar apenas aqui (repositório é o único ponto de contato).
  Future<void> submit(String formId, Map<String, dynamic> answers) async {
    try {
      await _dio.post(
        '/forms/$formId/responses',
        data: {
          'answers': answers.entries.map((e) {
            final v = e.value;
            if (v is List) {
              return {
                'questionId': e.key,
                'values': v.map((x) => x.toString()).toList(),
              };
            }
            return {'questionId': e.key, 'value': v.toString()};
          }).toList(),
        },
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}

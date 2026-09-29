import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/response_utils.dart';
import '../../../core/providers.dart';
import '../domain/attendance.dart';
import '../domain/prescription.dart';

final attendancesRepositoryProvider = Provider<AttendancesRepository>(
  (ref) => AttendancesRepository(ref.watch(dioProvider)),
);

/// Cliente fino de `/attendances` (histórico clínico + prescrições).
class AttendancesRepository {
  AttendancesRepository(this._dio);

  final Dio _dio;

  /// Lista atendimentos (backend escopa por papel via Bearer).
  Future<List<Attendance>> list({String? status}) async {
    try {
      final res = await _dio.get(
        '/attendances',
        queryParameters: {if (status != null) 'status': status},
      );
      final items = asJsonList(res.data).map(Attendance.fromJson).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return items;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Página de atendimentos de um profissional (para scroll infinito).
  /// O backend ordena por `attendanceDate desc` e devolve o envelope
  /// `{ total, page, pageSize, data }` — [asJsonList] extrai o `data`.
  Future<List<Attendance>> listByProfessional({
    required String professionalId,
    int page = 1,
    int pageSize = 15,
    String? status,
  }) async {
    try {
      final res = await _dio.get(
        '/attendances',
        queryParameters: {
          'professionalId': professionalId,
          'page': page,
          'pageSize': pageSize,
          if (status != null) 'status': status,
        },
      );
      return asJsonList(res.data).map(Attendance.fromJson).toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Detalhe com prescrições incluídas.
  Future<Attendance> getById(String id) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/attendances/$id');
      return Attendance.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Registra um atendimento (lado médico) — `POST /attendances`.
  ///
  /// [treatment] é o texto que o paciente lê ("descrição para você").
  /// Notas privadas do médico NÃO entram aqui — ficam device-only e cifradas.
  Future<Attendance> create({
    required String patientId,
    required String professionalId,
    required DateTime attendanceDate,
    String? appointmentId,
    String? chiefComplaint,
    String? diagnosis,
    String? treatment,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/attendances',
        data: {
          'patientId': patientId,
          'professionalId': professionalId,
          'attendanceDate': attendanceDate.toIso8601String(),
          if (appointmentId != null) 'appointmentId': appointmentId,
          if (chiefComplaint != null && chiefComplaint.isNotEmpty)
            'chiefComplaint': chiefComplaint,
          if (diagnosis != null && diagnosis.isNotEmpty) 'diagnosis': diagnosis,
          if (treatment != null && treatment.isNotEmpty) 'treatment': treatment,
        },
      );
      return Attendance.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Anexa uma prescrição ao atendimento — `POST /attendances/:id/prescriptions`.
  Future<Prescription> createPrescription(
    String attendanceId,
    Prescription prescription,
  ) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/attendances/$attendanceId/prescriptions',
        data: prescription.toCreateJson(),
      );
      return Prescription.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}

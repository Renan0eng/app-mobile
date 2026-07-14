import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/response_utils.dart';
import '../../../core/providers.dart';
import '../domain/appointment.dart';

final appointmentsRepositoryProvider = Provider<AppointmentsRepository>(
  (ref) => AppointmentsRepository(ref.watch(dioProvider)),
);

/// Cliente fino de `/appointments` (consulta e retorno).
class AppointmentsRepository {
  AppointmentsRepository(this._dio);

  final Dio _dio;

  /// Lista agendamentos (o backend escopa por papel via Bearer). Filtros
  /// opcionais espelham o DTO real (`status`, datas, nomes).
  Future<List<Appointment>> list({
    String? status,
    String? patientName,
    String? doctorName,
  }) async {
    try {
      final res = await _dio.get(
        '/appointments',
        queryParameters: {
          if (status != null) 'status': status,
          if (patientName != null) 'patientName': patientName,
          if (doctorName != null) 'doctorName': doctorName,
        },
      );
      return asJsonList(res.data).map(Appointment.fromJson).toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Próximo agendamento futuro não cancelado (para o cartão da Home).
  Future<Appointment?> next() async {
    final all = await list();
    final now = DateTime.now();
    final upcoming = all
        .where((a) =>
            a.status != AppointmentStatus.cancelado &&
            a.scheduledAt.isAfter(now))
        .toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return upcoming.isEmpty ? null : upcoming.first;
  }

  /// Cria um agendamento/retorno. Envia as colunas reais de modalidade.
  Future<Appointment> create({
    required String patientId,
    required DateTime scheduledAt,
    String? doctorId,
    String? professionalId,
    AppointmentModality modality = AppointmentModality.presencial,
    String? location,
    String? meetingUrl,
    String? originAttendanceId,
    String? notes,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/appointments',
        data: {
          'patientId': patientId,
          'scheduledAt': scheduledAt.toIso8601String(),
          if (doctorId != null) 'doctorId': doctorId,
          if (professionalId != null) 'professionalId': professionalId,
          'modality': modalityToApi(modality),
          if (modality == AppointmentModality.presencial && location != null)
            'location': location,
          if (modality == AppointmentModality.remoto && meetingUrl != null)
            'meetingUrl': meetingUrl,
          if (originAttendanceId != null)
            'originAttendanceId': originAttendanceId,
          if (notes != null) 'notes': notes,
        },
      );
      return Appointment.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../appointments/data/appointments_repository.dart';
import '../../appointments/domain/appointment.dart';
import '../../attendances/data/attendances_repository.dart';
import '../../attendances/domain/attendance.dart';
import '../../exams/data/exams_repository.dart';
import '../../exams/domain/exam_request.dart';
import '../../forms/data/forms_repository.dart';
import '../../forms/domain/pain_form.dart';

/// Próximo atendimento do paciente (cartão da Home).
final nextAppointmentProvider = FutureProvider.autoDispose<Appointment?>(
  (ref) => ref.watch(appointmentsRepositoryProvider).next(),
);

/// Formulários atribuídos ao paciente.
final myFormsProvider = FutureProvider.autoDispose<List<FormSummary>>(
  (ref) => ref.watch(formsRepositoryProvider).myForms(),
);

/// Primeiro formulário ainda não respondido (cartão "Formulário pendente").
final pendingFormProvider = FutureProvider.autoDispose<FormSummary?>((ref) async {
  final forms = await ref.watch(myFormsProvider.future);
  final pending = forms.where((f) => !f.answered);
  return pending.isEmpty ? null : pending.first;
});

/// Nível de dor atual do paciente (cartão "Nível de dor hoje"). null = sem
/// registro.
final currentPainLevelProvider = FutureProvider.autoDispose<int?>(
  (ref) => ref.watch(formsRepositoryProvider).latestPainLevel(),
);

/// Histórico de atendimentos do paciente.
final myAttendancesProvider = FutureProvider.autoDispose<List<Attendance>>(
  (ref) => ref.watch(attendancesRepositoryProvider).list(),
);

/// Detalhe de um atendimento (com prescrições).
final attendanceDetailProvider =
    FutureProvider.autoDispose.family<Attendance, String>(
  (ref, id) => ref.watch(attendancesRepositoryProvider).getById(id),
);

/// Exames solicitados a mim (opcionalmente filtrados por retorno).
final myExamsProvider =
    FutureProvider.autoDispose.family<List<ExamRequest>, String?>(
  (ref, appointmentId) =>
      ref.watch(examsRepositoryProvider).mine(appointmentId: appointmentId),
);

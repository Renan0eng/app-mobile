import '../../exams/domain/exam_request.dart';
import 'prescription.dart';

/// Status do atendimento — espelha o enum do backend (`AttendanceStatus`).
enum AttendanceStatus { emAndamento, concluido, cancelado }

AttendanceStatus attendanceStatusFrom(String? raw) {
  switch (raw) {
    case 'Concluido':
    case 'Concluído':
      return AttendanceStatus.concluido;
    case 'Cancelado':
      return AttendanceStatus.cancelado;
    case 'EmAndamento':
    case 'Em andamento':
    default:
      return AttendanceStatus.emAndamento;
  }
}

String attendanceStatusLabel(AttendanceStatus s) => switch (s) {
      AttendanceStatus.concluido => 'Concluído',
      AttendanceStatus.cancelado => 'Cancelado',
      AttendanceStatus.emAndamento => 'Em andamento',
    };

/// Atendimento clínico — mapeia `Attendance` do backend.
///
/// [description] é o texto que o paciente vê ("DESCRIÇÃO PARA VOCÊ"): usa
/// `treatment` e cai para `diagnosis` se ausente. Notas privadas do médico
/// NÃO entram aqui (ficam device-only).
class Attendance {
  const Attendance({
    required this.id,
    required this.patientId,
    required this.status,
    required this.createdAt,
    required this.attendanceDate,
    this.appointmentId,
    this.doctorId,
    this.doctorName,
    this.patientName,
    this.description,
    this.prescriptions = const [],
    this.examRequests = const [],
  });

  final String id;
  final String patientId;
  final AttendanceStatus status;
  final DateTime createdAt;

  /// Data do atendimento (usada na ordenação/exibição). Cai para [createdAt].
  final DateTime attendanceDate;
  final String? appointmentId;
  final String? doctorId;
  final String? doctorName;
  final String? patientName;
  final String? description;
  final List<Prescription> prescriptions;
  final List<ExamRequest> examRequests;

  bool get isDone => status == AttendanceStatus.concluido;

  factory Attendance.fromJson(Map<String, dynamic> json) {
    final rawPrescriptions = (json['prescriptions'] as List?) ?? const [];
    final rawExams = (json['examRequests'] as List?) ?? const [];
    final treatment = json['treatment'] as String?;
    final diagnosis = json['diagnosis'] as String?;
    final createdAt = DateTime.parse(
      (json['createdAt'] ?? json['date'] ?? DateTime.now().toIso8601String())
          .toString(),
    );
    final attendanceDate = json['attendanceDate'] != null
        ? DateTime.tryParse(json['attendanceDate'].toString()) ?? createdAt
        : createdAt;
    return Attendance(
      id: json['id'].toString(),
      patientId: (json['patientId'] ?? '').toString(),
      status: attendanceStatusFrom(json['status'] as String?),
      createdAt: createdAt,
      attendanceDate: attendanceDate,
      appointmentId: json['appointmentId'] as String?,
      doctorId: (json['doctorId'] ?? json['professionalId']) as String?,
      doctorName: (json['doctor'] ?? json['professional'])?['name'] as String?,
      patientName: json['patient']?['name'] as String?,
      description: (treatment != null && treatment.isNotEmpty)
          ? treatment
          : diagnosis,
      prescriptions: rawPrescriptions
          .map((p) => Prescription.fromJson((p as Map).cast<String, dynamic>()))
          .toList(),
      examRequests: rawExams
          .map((e) => ExamRequest.fromJson((e as Map).cast<String, dynamic>()))
          .toList(),
    );
  }
}

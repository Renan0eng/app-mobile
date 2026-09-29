/// Status da solicitação de exame — espelha `ExamRequestStatus` do backend.
enum ExamStatus { pendente, enviado, avaliado, cancelado }

ExamStatus examStatusFrom(String? raw) {
  switch (raw) {
    case 'Enviado':
      return ExamStatus.enviado;
    case 'Avaliado':
      return ExamStatus.avaliado;
    case 'Cancelado':
      return ExamStatus.cancelado;
    case 'Pendente':
    default:
      return ExamStatus.pendente;
  }
}

/// Item de exame que o médico está prestes a solicitar (ainda não persistido).
/// Vira um `ExamItemDto` no corpo de `POST /exam-requests`.
class ExamItemDraft {
  const ExamItemDraft({required this.name, this.instructions});

  final String name;
  final String? instructions;
}

/// Exame solicitado pelo médico ao paciente (model `ExamRequest`).
class ExamRequest {
  const ExamRequest({
    required this.id,
    required this.patientId,
    required this.name,
    required this.status,
    this.instructions,
    this.appointmentId,
    this.attendanceId,
    this.resultUrl,
    this.resultFileName,
    this.appointmentAt,
    required this.createdAt,
  });

  final String id;
  final String patientId;
  final String name;
  final ExamStatus status;
  final String? instructions;
  final String? appointmentId;
  final String? attendanceId;
  final String? resultUrl;
  final String? resultFileName;
  final DateTime? appointmentAt; // data do retorno vinculado
  final DateTime createdAt;

  bool get isPending => status == ExamStatus.pendente;

  factory ExamRequest.fromJson(Map<String, dynamic> json) {
    final appt = json['appointment'] as Map<String, dynamic>?;
    return ExamRequest(
      id: json['id'].toString(),
      patientId: (json['patientId'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      status: examStatusFrom(json['status'] as String?),
      instructions: json['instructions'] as String?,
      appointmentId: json['appointmentId'] as String?,
      attendanceId: json['attendanceId'] as String?,
      resultUrl: json['resultUrl'] as String?,
      resultFileName: json['resultFileName'] as String?,
      appointmentAt: appt?['scheduledAt'] != null
          ? DateTime.tryParse(appt!['scheduledAt'] as String)
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}

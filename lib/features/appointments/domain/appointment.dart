/// Status do agendamento — espelha `AppointmentStatus` do backend.
enum AppointmentStatus { pendente, confirmado, cancelado, completo }

AppointmentStatus appointmentStatusFrom(String? raw) {
  switch (raw) {
    case 'Confirmado':
      return AppointmentStatus.confirmado;
    case 'Cancelado':
      return AppointmentStatus.cancelado;
    case 'Completo':
      return AppointmentStatus.completo;
    case 'Pendente':
    default:
      return AppointmentStatus.pendente;
  }
}

String appointmentStatusApi(AppointmentStatus s) => switch (s) {
      AppointmentStatus.pendente => 'Pendente',
      AppointmentStatus.confirmado => 'Confirmado',
      AppointmentStatus.cancelado => 'Cancelado',
      AppointmentStatus.completo => 'Completo',
    };

/// Modalidade de consulta. Já existe como coluna no backend
/// (`Appointment.modality` = Presencial | Remoto), com `location` e
/// `meetingUrl`. Mantemos fallback ao antigo `[MOD:][LOC:]` no `notes` para
/// registros anteriores à migração.
enum AppointmentModality { presencial, remoto }

AppointmentModality _modalityFromApi(String? raw) =>
    raw == 'Remoto' ? AppointmentModality.remoto : AppointmentModality.presencial;

String modalityToApi(AppointmentModality m) =>
    m == AppointmentModality.remoto ? 'Remoto' : 'Presencial';

class Appointment {
  const Appointment({
    required this.id,
    required this.patientId,
    required this.scheduledAt,
    required this.status,
    this.doctorId,
    this.professionalId,
    this.responseId,
    this.notes,
    this.modality = AppointmentModality.presencial,
    this.location,
    this.meetingUrl,
    this.patientName,
    this.doctorName,
  });

  final String id;
  final String patientId;
  final String? doctorId;
  final String? professionalId;
  final String? responseId;
  final DateTime scheduledAt;
  final AppointmentStatus status;
  final String? notes;
  final AppointmentModality modality;
  final String? location;
  final String? meetingUrl;
  final String? patientName;
  final String? doctorName;

  bool get isRemote => modality == AppointmentModality.remoto;

  factory Appointment.fromJson(Map<String, dynamic> json) {
    final rawNotes = json['notes'] as String?;
    final fallback = _parseNotes(rawNotes);
    // Prefere as colunas reais; cai no antigo encoding em notes se ausentes.
    final hasRealModality = json['modality'] != null;
    return Appointment(
      id: json['id'].toString(),
      patientId: (json['patientId'] ?? '').toString(),
      doctorId: json['doctorId'] as String?,
      professionalId: json['professionalId'] as String?,
      responseId: json['responseId'] as String?,
      scheduledAt: DateTime.parse(json['scheduledAt'] as String),
      status: appointmentStatusFrom(json['status'] as String?),
      notes: hasRealModality ? rawNotes : fallback.cleanNotes,
      modality: hasRealModality
          ? _modalityFromApi(json['modality'] as String?)
          : fallback.modality,
      location: (json['location'] as String?) ?? fallback.location,
      meetingUrl: json['meetingUrl'] as String?,
      patientName: json['patient']?['name'] as String?,
      doctorName: (json['doctor'] ?? json['professional'])?['name'] as String?,
    );
  }

  /// Serializa modalidade/local de volta para o campo `notes`.
  static String encodeNotes({
    required AppointmentModality modality,
    String? location,
    String? freeNotes,
  }) {
    final buf = StringBuffer('[MOD:${modality.name}]');
    if (modality == AppointmentModality.presencial &&
        (location?.isNotEmpty ?? false)) {
      buf.write('[LOC:$location]');
    }
    if (freeNotes?.isNotEmpty ?? false) buf.write(' $freeNotes');
    return buf.toString();
  }
}

class _ParsedNotes {
  const _ParsedNotes(this.modality, this.location, this.cleanNotes);
  final AppointmentModality modality;
  final String? location;
  final String? cleanNotes;
}

_ParsedNotes _parseNotes(String? notes) {
  if (notes == null || notes.isEmpty) {
    return const _ParsedNotes(AppointmentModality.presencial, null, null);
  }
  var modality = AppointmentModality.presencial;
  String? location;

  final modMatch = RegExp(r'\[MOD:(presencial|remoto)\]').firstMatch(notes);
  if (modMatch != null) {
    modality = modMatch.group(1) == 'remoto'
        ? AppointmentModality.remoto
        : AppointmentModality.presencial;
  }
  final locMatch = RegExp(r'\[LOC:([^\]]*)\]').firstMatch(notes);
  if (locMatch != null) location = locMatch.group(1);

  final clean = notes
      .replaceAll(RegExp(r'\[MOD:[^\]]*\]'), '')
      .replaceAll(RegExp(r'\[LOC:[^\]]*\]'), '')
      .trim();

  return _ParsedNotes(modality, location, clean.isEmpty ? null : clean);
}

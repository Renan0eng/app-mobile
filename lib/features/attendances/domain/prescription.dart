/// Prescrição de medicamento — mapeia `AttendancePrescription` do backend.
///
/// Campos idênticos aos do design: quantidade (dosage), frequência/tempo
/// (frequency + duration) e modo de uso (instructions).
class Prescription {
  const Prescription({
    this.id,
    required this.medication,
    required this.dosage,
    required this.frequency,
    required this.duration,
    this.instructions,
  });

  final String? id;
  final String medication; // Ex.: "Ibuprofeno 600 mg"
  final String dosage; // Quantidade por dose — Ex.: "1 comprimido"
  final String frequency; // Ex.: "8 em 8 horas"
  final String duration; // Ex.: "7 dias"
  final String? instructions; // Modo de uso — Ex.: "Via oral, após as refeições"

  factory Prescription.fromJson(Map<String, dynamic> json) => Prescription(
        id: json['id']?.toString(),
        medication: (json['medication'] ?? '').toString(),
        dosage: (json['dosage'] ?? '').toString(),
        frequency: (json['frequency'] ?? '').toString(),
        duration: (json['duration'] ?? '').toString(),
        instructions: json['instructions'] as String?,
      );

  /// Corpo esperado por `POST /attendances/:id/prescriptions`.
  Map<String, dynamic> toCreateJson() => {
        'medication': medication,
        'dosage': dosage,
        'frequency': frequency,
        'duration': duration,
        if (instructions != null && instructions!.isNotEmpty)
          'instructions': instructions,
      };
}

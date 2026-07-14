import 'prescription.dart';

/// Agenda de doses derivada dos campos reais da prescrição + data de início.
///
/// O backend não guarda horários/contadores de lembrete (isso é a Fase 5). Aqui
/// derivamos "Dia X/Y", horários e "Restam N" a partir de `frequency`,
/// `duration`, `dosage` e da data do atendimento — para alimentar o card de
/// prescrições exatamente como no design.
class MedicationSchedule {
  MedicationSchedule({
    required this.dosesPerDay,
    required this.times,
    required this.currentDay,
    required this.totalDays,
    required this.remainingUnits,
    required this.unitLabel,
  });

  final int dosesPerDay;
  final List<String> times; // "08:00", "16:00", ...
  final int? currentDay; // 1-based; null se sem duração
  final int? totalDays;
  final int? remainingUnits;
  final String unitLabel; // "comp.", "un.", ...

  bool get hasProgress => currentDay != null && totalDays != null;

  /// Próxima dose a partir de [from] (hoje/amanhã). Retorna a hora "HH:MM".
  String? nextDoseTime([DateTime? from]) {
    if (times.isEmpty) return null;
    final now = from ?? DateTime.now();
    final minutesNow = now.hour * 60 + now.minute;
    for (final t in times) {
      final parts = t.split(':');
      final m = int.parse(parts[0]) * 60 + int.parse(parts[1]);
      if (m > minutesNow) return t;
    }
    return times.first; // amanhã
  }

  factory MedicationSchedule.from(Prescription p, {DateTime? startDate}) {
    final doses = _dosesPerDay(p.frequency);
    final times = _times(doses);
    final total = _durationDays(p.duration);
    final qtyPerDose = _qtyPerDose(p.dosage);

    int? current;
    int? remaining;
    if (total != null && startDate != null) {
      final elapsed = DateTime.now().difference(_dayStart(startDate)).inDays;
      current = (elapsed + 1).clamp(1, total).toInt();
      final rd = (total - (current - 1)) * doses;
      remaining = (rd < 0 ? 0 : rd) * qtyPerDose;
    }

    return MedicationSchedule(
      dosesPerDay: doses,
      times: times,
      currentDay: current,
      totalDays: total,
      remainingUnits: remaining,
      unitLabel: _unitLabel(p.dosage),
    );
  }

  static DateTime _dayStart(DateTime d) => DateTime(d.year, d.month, d.day);

  static int _dosesPerDay(String frequency) {
    final f = frequency.toLowerCase();
    final interval = RegExp(r'(\d+)\s*em\s*\d+').firstMatch(f);
    if (interval != null) {
      final h = int.tryParse(interval.group(1)!) ?? 24;
      if (h > 0) return (24 / h).round().clamp(1, 12).toInt();
    }
    final xDay = RegExp(r'(\d+)\s*x').firstMatch(f);
    if (xDay != null) return (int.tryParse(xDay.group(1)!) ?? 1).clamp(1, 12).toInt();
    if (f.contains('uma vez') || f.contains('1 vez')) return 1;
    if (f.contains('duas') || f.contains('2 vez')) return 2;
    if (f.contains('três') || f.contains('tres') || f.contains('3 vez')) return 3;
    return 1;
  }

  static List<String> _times(int dosesPerDay) {
    if (dosesPerDay <= 1) return const ['08:00'];
    final interval = (24 / dosesPerDay).round();
    return List.generate(dosesPerDay, (i) {
      final h = (8 + i * interval) % 24;
      return '${h.toString().padLeft(2, '0')}:00';
    });
  }

  static int? _durationDays(String duration) {
    final d = duration.toLowerCase();
    final days = RegExp(r'(\d+)\s*dia').firstMatch(d);
    if (days != null) return int.tryParse(days.group(1)!);
    final weeks = RegExp(r'(\d+)\s*semana').firstMatch(d);
    if (weeks != null) {
      final n = int.tryParse(weeks.group(1)!);
      return n == null ? null : n * 7;
    }
    return null;
  }

  static int _qtyPerDose(String dosage) {
    final m = RegExp(r'(\d+)').firstMatch(dosage);
    return m == null ? 1 : (int.tryParse(m.group(1)!) ?? 1);
  }

  static String _unitLabel(String dosage) {
    final d = dosage.toLowerCase();
    if (d.contains('comprimido') || d.contains('comp')) return 'comp.';
    if (d.contains('cápsula') || d.contains('capsula') || d.contains('cáps')) {
      return 'cáps.';
    }
    if (d.contains('gota')) return 'gotas';
    if (d.contains('ml')) return 'ml';
    return 'un.';
  }
}

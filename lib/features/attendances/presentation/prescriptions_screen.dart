import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/shared.dart';
import '../../patient/presentation/patient_providers.dart';
import '../domain/attendance.dart';
import '../domain/medication_schedule.dart';
import '../domain/prescription.dart';
import 'widgets/medication_reminder_card.dart';

/// Um medicamento ativo + sua agenda derivada.
class _ActiveMed {
  _ActiveMed(this.prescription, this.schedule);
  final Prescription prescription;
  final MedicationSchedule schedule;
}

/// Prescrições ativas do paciente — medicamentos do atendimento concluído mais
/// recente, com horários e contadores (design `prescricoes.png`).
class PrescriptionsScreen extends ConsumerWidget {
  const PrescriptionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attendances = ref.watch(myAttendancesProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => ref.invalidate(myAttendancesProvider),
          child: AsyncView<List<Attendance>>(
            value: attendances,
            onRetry: () => ref.invalidate(myAttendancesProvider),
            data: (list) {
              final meds = _activeMeds(list);
              if (meds.isEmpty) {
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    _Header(),
                    SizedBox(height: 60),
                    EmptyState(
                      icon: Icons.medication_outlined,
                      title: 'Sem prescrições ativas',
                      message:
                          'Os medicamentos receitados nos atendimentos aparecem aqui.',
                    ),
                  ],
                );
              }
              final next = _nextDose(meds);
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  const _Header(),
                  if (next != null) ...[
                    InfoBanner(
                      label: 'Próxima dose',
                      value: next,
                      tone: PillToneLike.warn,
                    ),
                    AppGap.vLg,
                  ],
                  for (final m in meds) ...[
                    MedicationReminderCard(
                      prescription: m.prescription,
                      schedule: m.schedule,
                    ),
                    AppGap.vMd,
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  List<_ActiveMed> _activeMeds(List<Attendance> list) {
    final withMeds = list.where((a) => a.prescriptions.isNotEmpty).toList();
    if (withMeds.isEmpty) return const [];
    final done = withMeds.where((a) => a.isDone);
    final source = done.isNotEmpty ? done.first : withMeds.first;
    return source.prescriptions
        .map((p) => _ActiveMed(
              p,
              MedicationSchedule.from(p, startDate: source.createdAt),
            ))
        .toList();
  }

  /// "16:00 · Ibuprofeno" — dose mais próxima entre os medicamentos.
  String? _nextDose(List<_ActiveMed> meds) {
    String? bestTime;
    String? bestMed;
    for (final m in meds) {
      final t = m.schedule.nextDoseTime();
      if (t == null) continue;
      if (bestTime == null || t.compareTo(bestTime) < 0) {
        bestTime = t;
        bestMed = splitName(m.prescription.medication);
      }
    }
    if (bestTime == null) return null;
    return '$bestTime · $bestMed';
  }

  /// Só o nome do medicamento para o rótulo da próxima dose.
  static String splitName(String medication) {
    final m = RegExp(r'^(.*?)(\d[\d.,]*\s*(?:mg|mcg|g|ml|ui|%)\b.*)$',
            caseSensitive: false)
        .firstMatch(medication.trim());
    return m == null ? medication.trim() : m.group(1)!.trim();
  }
}

class _Header extends StatelessWidget {
  const _Header();
  @override
  Widget build(BuildContext context) => const AppScreenHeader(
        title: 'Minhas prescrições',
        subtitle: 'Ativas · lembretes ligados',
      );
}

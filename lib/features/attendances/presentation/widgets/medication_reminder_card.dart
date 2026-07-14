import 'package:flutter/material.dart';

import '../../../../shared/shared.dart';
import '../../domain/medication_schedule.dart';
import '../../domain/prescription.dart';

/// Cartão de medicamento da tela de PRESCRIÇÕES (design `prescricoes.png`):
/// nome, horários das doses, pill verde "Dia X/Y", quantidade, "Restam" e
/// modo de uso. Os contadores vêm de [MedicationSchedule] (derivados dos campos
/// reais + data de início).
class MedicationReminderCard extends StatelessWidget {
  const MedicationReminderCard({
    super.key,
    required this.prescription,
    required this.schedule,
  });

  final Prescription prescription;
  final MedicationSchedule schedule;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = prescription;
    final times = schedule.times.join(' · ');

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.medication,
                        style: text.titleMedium
                            ?.copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
                    if (times.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(times, style: text.bodySmall),
                    ],
                  ],
                ),
              ),
              if (schedule.hasProgress) ...[
                AppGap.hSm,
                StatusPill('Dia ${schedule.currentDay}/${schedule.totalDays}',
                    tone: PillTone.ok, dense: true),
              ],
            ],
          ),
          AppGap.vMd,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: LabeledValue(label: 'Quantidade', value: p.dosage),
              ),
              AppGap.hMd,
              Expanded(
                child: LabeledValue(
                  label: 'Restam',
                  value: schedule.remainingUnits != null
                      ? '${schedule.remainingUnits} ${schedule.unitLabel}'
                      : '—',
                ),
              ),
            ],
          ),
          if (p.instructions != null && p.instructions!.isNotEmpty) ...[
            AppGap.vSm,
            LabeledValue(label: 'Modo de uso', value: p.instructions!),
          ],
        ],
      ),
    );
  }
}

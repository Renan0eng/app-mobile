import 'package:flutter/material.dart';

import '../../../../shared/shared.dart';
import '../../domain/prescription.dart';

/// Separa "Ibuprofeno 600 mg" em nome + dosagem ("Ibuprofeno", "600 mg").
({String name, String? strength}) splitMedication(String medication) {
  final m = RegExp(r'^(.*?)(\d[\d.,]*\s*(?:mg|mcg|g|ml|ui|%)\b.*)$',
          caseSensitive: false)
      .firstMatch(medication.trim());
  if (m == null) return (name: medication.trim(), strength: null);
  final name = m.group(1)!.trim();
  final strength = m.group(2)!.trim();
  return (name: name.isEmpty ? medication.trim() : name, strength: strength);
}

/// Forma farmacêutica derivada da quantidade ("comprimido", "cápsula"...).
String? _formLabel(String dosage) {
  final d = dosage.toLowerCase();
  if (d.contains('comprimido')) return 'comprimido';
  if (d.contains('cápsula') || d.contains('capsula')) return 'cápsula';
  if (d.contains('gota')) return 'gotas';
  if (d.contains('ml')) return 'ml';
  if (d.contains('sachê') || d.contains('sache')) return 'sachê';
  return null;
}

/// Cartão de medicamento do DETALHE do atendimento (design
/// `atendimento_detalhe.png`): nome + dosagem, pill de duração, quantidade,
/// frequência e modo de uso.
class PrescriptionCard extends StatelessWidget {
  const PrescriptionCard({super.key, required this.prescription});

  final Prescription prescription;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = prescription;
    final med = splitMedication(p.medication);
    final form = _formLabel(p.dosage);
    final subtitle = [
      if (med.strength != null) med.strength!,
      if (form != null) form,
    ].join(' · ');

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
                    Text(med.name,
                        style: text.titleMedium
                            ?.copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(subtitle, style: text.bodySmall),
                    ],
                  ],
                ),
              ),
              if (p.duration.isNotEmpty) ...[
                AppGap.hSm,
                StatusPill(p.duration, tone: PillTone.crit, dense: true),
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
                child: LabeledValue(label: 'Frequência', value: p.frequency),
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

import 'package:flutter/material.dart';

import '../../core/theme/dimens.dart';
import 'section_label.dart';

/// Caixa "rótulo em cima, valor embaixo" usada nos detalhes de prescrição
/// (QUANTIDADE / FREQUÊNCIA / MODO DE USO / RESTAM).
class LabeledValue extends StatelessWidget {
  const LabeledValue({
    super.key,
    required this.label,
    required this.value,
    this.boxed = true,
  });

  final String label;
  final String value;
  final bool boxed;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final inner = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        SectionLabel(label),
        const SizedBox(height: 4),
        Text(
          value,
          style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );

    if (!boxed) return inner;

    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.onSurface.withValues(alpha: 0.03),
        borderRadius: AppRadius.innerR,
        border: Border.all(color: scheme.onSurface.withValues(alpha: 0.07)),
      ),
      child: inner,
    );
  }
}

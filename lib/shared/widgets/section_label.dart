import 'package:flutter/material.dart';

/// Rótulo de seção em caixa alta, espaçado e discreto
/// (ex.: "DESCRIÇÃO PARA VOCÊ", "MEDICAMENTOS PRESCRITOS").
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).textTheme.bodySmall?.color;
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        color: color ?? muted,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Barra segmentada de intensidade de dor (0–10).
///
/// Usada no cartão "Nível de dor hoje" (só leitura) e na pergunta de
/// intensidade do formulário (interativa, quando [onChanged] é informado).
class PainScale extends StatelessWidget {
  const PainScale({
    super.key,
    required this.value,
    this.max = 10,
    this.onChanged,
    this.height = 12,
  });

  final int value;
  final int max;
  final ValueChanged<int>? onChanged;
  final double height;

  Color _fillFor(BuildContext context, int index) {
    final health = Theme.of(context).extension<HealthColors>()!;
    // Escala de dor: sempre vermelha (crit) — o design usa um único tom.
    return health.crit;
  }

  @override
  Widget build(BuildContext context) {
    final empty = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.10);

    return Row(
      children: List.generate(max, (i) {
        final filled = i < value;
        final seg = Expanded(
          child: Container(
            height: height,
            margin: EdgeInsets.only(right: i == max - 1 ? 0 : 5),
            decoration: BoxDecoration(
              color: filled ? _fillFor(context, i) : empty,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        );
        if (onChanged == null) return seg;
        return Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onChanged!(i + 1),
            child: Padding(
              padding: EdgeInsets.only(right: i == max - 1 ? 0 : 5),
              child: Container(
                height: height,
                decoration: BoxDecoration(
                  color: filled ? _fillFor(context, i) : empty,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

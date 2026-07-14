import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/dimens.dart';

/// Tom semântico de um selo de status.
enum PillTone { brand, ok, warn, crit, info, neutral }

/// Selo arredondado de status (ex.: "Enviado", "Pendente", "Concluído · acesso
/// restrito", "7 dias"). Fundo tingido + texto na cor do tom.
class StatusPill extends StatelessWidget {
  const StatusPill(
    this.label, {
    super.key,
    this.tone = PillTone.neutral,
    this.icon,
    this.dense = false,
  });

  final String label;
  final PillTone tone;
  final IconData? icon;
  final bool dense;

  Color _color(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final health = Theme.of(context).extension<HealthColors>()!;
    return switch (tone) {
      PillTone.brand => scheme.primary,
      PillTone.ok => health.ok,
      PillTone.warn => health.warn,
      PillTone.crit => health.crit,
      PillTone.info => health.info,
      PillTone.neutral => Theme.of(context).textTheme.bodySmall!.color!,
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = _color(context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 10 : 12,
        vertical: dense ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.14),
        borderRadius: AppRadius.pillR,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: dense ? 13 : 15, color: c),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              color: c,
              fontSize: dense ? 12 : 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

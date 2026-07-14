import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/dimens.dart';

/// Faixa de destaque tingida (ex.: "Próximo atendimento", "Próxima dose",
/// "Entregar até"). Fundo forte quando [filled] (cartão azul do topo da Home)
/// ou tingido suave para avisos secundários.
class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.label,
    this.value,
    this.child,
    this.tone = PillToneLike.brand,
    this.filled = false,
    this.onTap,
  });

  final String label;
  final String? value;
  final Widget? child;
  final PillToneLike tone;
  final bool filled;
  final VoidCallback? onTap;

  Color _accent(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final health = Theme.of(context).extension<HealthColors>()!;
    return switch (tone) {
      PillToneLike.brand => scheme.primary,
      PillToneLike.warn => health.warn,
      PillToneLike.info => health.info,
    };
  }

  /// Fundo do banner preenchido — cor fixa (não depende do brilho do tema) para
  /// manter contraste do texto branco em claro e escuro.
  Color _filledBg() => switch (tone) {
        PillToneLike.brand => AppColors.brand,
        PillToneLike.warn => AppColors.warn,
        PillToneLike.info => AppColors.info,
      };

  @override
  Widget build(BuildContext context) {
    final accent = _accent(context);
    final onFilled = Colors.white;
    final bg = filled ? _filledBg() : accent.withValues(alpha: 0.12);
    final labelColor = filled ? onFilled.withValues(alpha: 0.85) : accent;
    final valueColor = filled ? onFilled : accent;

    final content = Container(
      width: double.infinity,
      padding: EdgeInsets.all(filled ? 20 : 16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.cardR,
        border: filled
            ? null
            : Border.all(color: accent.withValues(alpha: 0.28)),
      ),
      child: child ??
          Row(
            children: [
              Text(
                label,
                style: TextStyle(
                  color: labelColor,
                  fontWeight: FontWeight.w700,
                  fontSize: filled ? 13 : 15,
                  letterSpacing: filled ? 0.8 : 0,
                ),
              ),
              const Spacer(),
              if (value != null)
                Text(
                  value!,
                  style: TextStyle(
                    color: valueColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
            ],
          ),
    );

    if (onTap == null) return content;
    return InkWell(
      borderRadius: AppRadius.cardR,
      onTap: onTap,
      child: content,
    );
  }
}

/// Tons aceitos por [InfoBanner] (subconjunto de PillTone relevante a faixas).
enum PillToneLike { brand, warn, info }

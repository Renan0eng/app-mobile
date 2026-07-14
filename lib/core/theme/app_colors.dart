import 'package:flutter/material.dart';

/// Paleta do PVAI Sem Dor (espelha o protótipo de design).
///
/// Acento único azul institucional; cores semânticas de saúde
/// separadas do acento da marca.
class AppColors {
  const AppColors._();

  // Marca
  static const Color brand = Color(0xFF1D4ED8);
  static const Color brandDark = Color(0xFF6B9BF0);

  // Superfícies — claro
  static const Color bgLight = Color(0xFFF9F9F7);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color inkLight = Color(0xFF0B0B0B);
  static const Color mutedLight = Color(0xFF52514E);

  // Superfícies — escuro
  static const Color bgDark = Color(0xFF0D0D0D);
  static const Color surfaceDark = Color(0xFF1C1C1A);
  static const Color inkDark = Color(0xFFF4F3EE);
  static const Color mutedDark = Color(0xFFA9A89E);

  // Semânticas de saúde (usadas em ambos os temas)
  static const Color ok = Color(0xFF2F7D57); // dor estável
  static const Color warn = Color(0xFFA86A12); // requer atenção
  static const Color crit = Color(0xFFC0392B); // dor intensa
  static const Color info = Color(0xFF3B5B8C); // sincronizado / remoto
  static const Color lock = Color(0xFF3D4A44); // só no dispositivo
}

/// Cores semânticas expostas via ThemeExtension para uso em qualquer widget:
///   Theme.of(context).extension<HealthColors>()!.crit
@immutable
class HealthColors extends ThemeExtension<HealthColors> {
  const HealthColors({
    required this.ok,
    required this.warn,
    required this.crit,
    required this.info,
    required this.lock,
  });

  final Color ok;
  final Color warn;
  final Color crit;
  final Color info;
  final Color lock;

  static const HealthColors standard = HealthColors(
    ok: AppColors.ok,
    warn: AppColors.warn,
    crit: AppColors.crit,
    info: AppColors.info,
    lock: AppColors.lock,
  );

  @override
  HealthColors copyWith({
    Color? ok,
    Color? warn,
    Color? crit,
    Color? info,
    Color? lock,
  }) {
    return HealthColors(
      ok: ok ?? this.ok,
      warn: warn ?? this.warn,
      crit: crit ?? this.crit,
      info: info ?? this.info,
      lock: lock ?? this.lock,
    );
  }

  @override
  HealthColors lerp(ThemeExtension<HealthColors>? other, double t) {
    if (other is! HealthColors) return this;
    return HealthColors(
      ok: Color.lerp(ok, other.ok, t)!,
      warn: Color.lerp(warn, other.warn, t)!,
      crit: Color.lerp(crit, other.crit, t)!,
      info: Color.lerp(info, other.info, t)!,
      lock: Color.lerp(lock, other.lock, t)!,
    );
  }
}

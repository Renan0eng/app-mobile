import 'package:flutter/widgets.dart';

/// Tokens de espaçamento — nenhum valor mágico nas telas.
class AppGap {
  const AppGap._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 14;
  static const double lg = 20;
  static const double xl = 28;

  // Alturas prontas para intercalar em Column/ListView.
  static const SizedBox vXs = SizedBox(height: xs);
  static const SizedBox vSm = SizedBox(height: sm);
  static const SizedBox vMd = SizedBox(height: md);
  static const SizedBox vLg = SizedBox(height: lg);
  static const SizedBox vXl = SizedBox(height: xl);

  static const SizedBox hSm = SizedBox(width: sm);
  static const SizedBox hMd = SizedBox(width: md);
}

/// Raios de canto padronizados.
class AppRadius {
  const AppRadius._();

  static const double card = 14;
  static const double inner = 10;
  static const double field = 11;
  static const double pill = 999;

  static const BorderRadius cardR = BorderRadius.all(Radius.circular(card));
  static const BorderRadius innerR = BorderRadius.all(Radius.circular(inner));
  static const BorderRadius pillR = BorderRadius.all(Radius.circular(pill));
}

/// Espaçamento horizontal padrão das telas (margem de conteúdo).
const EdgeInsets kScreenPadding = EdgeInsets.symmetric(horizontal: 20);

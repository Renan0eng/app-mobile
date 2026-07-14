import 'package:flutter/material.dart';

import '../../core/theme/dimens.dart';

/// Cartão base do app: fundo de superfície, borda sutil e cantos arredondados.
/// Toda seção "em cartão" do design usa este widget — sem cor/borda cru.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = borderColor ??
        scheme.onSurface.withValues(alpha: isDark ? 0.10 : 0.08);

    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? Theme.of(context).cardColor,
        borderRadius: AppRadius.cardR,
        border: Border.all(color: border),
      ),
      child: child,
    );

    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      borderRadius: AppRadius.cardR,
      child: InkWell(
        borderRadius: AppRadius.cardR,
        onTap: onTap,
        child: content,
      ),
    );
  }
}

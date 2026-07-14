import 'package:flutter/material.dart';

/// Variantes de botão do app.
enum AppButtonVariant { primary, secondary, tonal }

/// Botão base — encapsula estado de carregamento, ícone opcional e as variantes
/// do design. Cores/tamanhos vêm do tema (nada cru).
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.loading = false,
    this.icon,
    this.expand = true,
  });

  const AppButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
    this.expand = true,
  }) : variant = AppButtonVariant.secondary;

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool loading;
  final IconData? icon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final effectiveOnPressed = loading ? null : onPressed;

    Widget child = loading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: variant == AppButtonVariant.primary
                  ? scheme.onPrimary
                  : scheme.primary,
            ),
          )
        : Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[Icon(icon, size: 19), const SizedBox(width: 8)],
              Text(label),
            ],
          );

    switch (variant) {
      case AppButtonVariant.primary:
        return FilledButton(onPressed: effectiveOnPressed, child: child);
      case AppButtonVariant.tonal:
        return FilledButton.tonal(onPressed: effectiveOnPressed, child: child);
      case AppButtonVariant.secondary:
        return OutlinedButton(onPressed: effectiveOnPressed, child: child);
    }
  }
}

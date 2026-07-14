import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Severidade da mensagem — define ícone e cor de acento do SnackBar.
enum SnackKind { success, error, warning, info }

/// SnackBars padronizados nas 4 severidades (design 05_system/mensagens_*).
/// Use `AppSnackbar.success(context, '...')` etc.
class AppSnackbar {
  const AppSnackbar._();

  static void success(BuildContext c, String msg) =>
      _show(c, msg, SnackKind.success);
  static void error(BuildContext c, String msg) =>
      _show(c, msg, SnackKind.error);
  static void warning(BuildContext c, String msg) =>
      _show(c, msg, SnackKind.warning);
  static void info(BuildContext c, String msg) =>
      _show(c, msg, SnackKind.info);

  static void _show(BuildContext context, String message, SnackKind kind) {
    final health = Theme.of(context).extension<HealthColors>()!;
    final scheme = Theme.of(context).colorScheme;
    final (color, icon) = switch (kind) {
      SnackKind.success => (health.ok, Icons.check_circle_outline),
      SnackKind.error => (health.crit, Icons.error_outline),
      SnackKind.warning => (health.warn, Icons.warning_amber_outlined),
      SnackKind.info => (scheme.primary, Icons.info_outline),
    };

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.surface,
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: color.withValues(alpha: 0.4)),
        ),
        content: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

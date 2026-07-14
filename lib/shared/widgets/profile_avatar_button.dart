import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/auth_controller.dart';

/// Avatar do usuário com menu (Sair). Reutilizado nos cabeçalhos de tela.
class ProfileAvatarButton extends ConsumerWidget {
  const ProfileAvatarButton({super.key, this.onProfile});

  final VoidCallback? onProfile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return PopupMenuButton<String>(
      offset: const Offset(0, 48),
      onSelected: (v) {
        if (v == 'logout') {
          ref.read(authControllerProvider.notifier).logout();
        } else if (v == 'profile') {
          onProfile?.call();
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          enabled: false,
          child: Text(user?.name ?? '', style: text.bodySmall),
        ),
        const PopupMenuDivider(),
        if (onProfile != null)
          const PopupMenuItem(value: 'profile', child: Text('Perfil')),
        const PopupMenuItem(value: 'logout', child: Text('Sair')),
      ],
      child: CircleAvatar(
        radius: 22,
        backgroundColor: scheme.primary.withValues(alpha: 0.14),
        child: Text(
          user?.initials ?? '?',
          style: TextStyle(
            color: scheme.primary,
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_controller.dart';

/// AppBar reutilizável com título, subtítulo e avatar/menu do usuário.
class UserAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const UserAppBar({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return AppBar(
      titleSpacing: 16,
      toolbarHeight: 64,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title, style: text.titleLarge),
          if (subtitle != null)
            Text(subtitle!, style: text.bodySmall),
        ],
      ),
      actions: [
        PopupMenuButton<String>(
          offset: const Offset(0, 48),
          onSelected: (v) {
            if (v == 'logout') {
              ref.read(authControllerProvider.notifier).logout();
            }
          },
          itemBuilder: (_) => [
            PopupMenuItem(
              enabled: false,
              child: Text(user?.name ?? '', style: text.bodySmall),
            ),
            const PopupMenuDivider(),
            const PopupMenuItem(value: 'logout', child: Text('Sair')),
          ],
          child: Padding(
            padding: const EdgeInsets.only(right: 16),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: scheme.primary.withValues(alpha: 0.14),
              child: Text(
                user?.initials ?? '?',
                style: TextStyle(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

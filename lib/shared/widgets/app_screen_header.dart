import 'package:flutter/material.dart';

import '../../core/theme/dimens.dart';
import 'profile_avatar_button.dart';

/// Cabeçalho de tela (dentro do corpo rolável): título em serifa + subtítulo,
/// com avatar/menu opcional à direita. Espelha o topo das telas do design.
class AppScreenHeader extends StatelessWidget {
  const AppScreenHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.showAvatar = true,
    this.onProfile,
    this.leading,
    this.dense = false,
  });

  final String title;
  final String? subtitle;
  final bool showAvatar;
  final VoidCallback? onProfile;
  final Widget? leading;

  /// Título mais compacto (`titleLarge`) — usado em cabeçalhos tipo app-bar.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppGap.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (leading != null) ...[leading!, AppGap.hSm],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: dense ? text.titleLarge : text.headlineMedium),
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(subtitle!, style: text.bodySmall),
                ],
              ],
            ),
          ),
          if (showAvatar) ProfileAvatarButton(onProfile: onProfile),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'widgets/brand_logo.dart';

/// Tela inicial enquanto a sessão é verificada (ver redirect do go_router).
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BrandLogo(size: 64),
            const SizedBox(height: 20),
            Text('PVAI Sem Dor',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 6),
            Text('Prefeitura de Paranavaí · UNIPAR',
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 28),
            const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.4),
            ),
          ],
        ),
      ),
    );
  }
}

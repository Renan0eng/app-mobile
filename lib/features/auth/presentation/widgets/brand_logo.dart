import 'package:flutter/material.dart';

/// Logo em bloco do PVAI Sem Dor (marca "+").
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 52});

  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(size * 0.29),
      ),
      alignment: Alignment.center,
      child: Text(
        '+',
        style: TextStyle(
          fontFamily: 'serif',
          fontSize: size * 0.5,
          fontWeight: FontWeight.w700,
          color: scheme.onPrimary,
          height: 1,
        ),
      ),
    );
  }
}

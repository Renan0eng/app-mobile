import 'package:flutter/material.dart';

/// Papel escolhido no cadastro.
enum RegisterRole { paciente, profissional }

/// Alternador segmentado "Sou paciente" | "Sou profissional" (design do
/// cadastro). Selecionado = preenchido em azul.
class RoleSegmented extends StatelessWidget {
  const RoleSegmented({super.key, required this.value, required this.onChanged});

  final RegisterRole value;
  final ValueChanged<RegisterRole> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: scheme.onSurface.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.onSurface.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          _segment(context, 'Sou paciente', RegisterRole.paciente),
          _segment(context, 'Sou profissional', RegisterRole.profissional),
        ],
      ),
    );
  }

  Widget _segment(BuildContext context, String label, RegisterRole role) {
    final scheme = Theme.of(context).colorScheme;
    final selected = value == role;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(role),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? scheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected
                  ? scheme.onPrimary
                  : scheme.onSurface.withValues(alpha: 0.7),
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}

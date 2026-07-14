import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/date_format.dart';
import '../../../shared/shared.dart';
import '../../patient/presentation/patient_providers.dart';
import '../domain/attendance.dart';

/// Histórico de atendimentos do paciente.
class AttendancesListScreen extends ConsumerWidget {
  const AttendancesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attendances = ref.watch(myAttendancesProvider);

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(myAttendancesProvider),
      child: AsyncView<List<Attendance>>(
        value: attendances,
        onRetry: () => ref.invalidate(myAttendancesProvider),
        data: (list) {
          if (list.isEmpty) {
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                _Header(),
                SizedBox(height: 60),
                EmptyState(
                  icon: Icons.medical_information_outlined,
                  title: 'Nenhum atendimento',
                  message: 'Seu histórico clínico aparece aqui após a primeira consulta.',
                ),
              ],
            );
          }
          return ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            itemCount: list.length + 1,
            separatorBuilder: (_, i) =>
                i == 0 ? const SizedBox.shrink() : AppGap.vMd,
            itemBuilder: (_, i) {
              if (i == 0) {
                return Column(
                  children: [
                    const _Header(),
                    _PrescriptionsShortcut(
                      onTap: () => context.push('/patient/prescriptions'),
                    ),
                    AppGap.vMd,
                  ],
                );
              }
              final a = list[i - 1];
              return _AttendanceCard(
                attendance: a,
                onTap: () => context.push('/patient/attendances/${a.id}'),
              );
            },
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();
  @override
  Widget build(BuildContext context) => const AppScreenHeader(
        title: 'Atendimentos',
        subtitle: 'Histórico e prescrições',
      );
}

class _PrescriptionsShortcut extends StatelessWidget {
  const _PrescriptionsShortcut({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Icon(Icons.medication_outlined, color: scheme.primary),
          AppGap.hMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Minhas prescrições',
                    style: Theme.of(context).textTheme.titleMedium),
                Text('Medicamentos ativos e lembretes',
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          Icon(Icons.chevron_right,
              color: scheme.onSurface.withValues(alpha: 0.4)),
        ],
      ),
    );
  }
}

class _AttendanceCard extends StatelessWidget {
  const _AttendanceCard({required this.attendance, required this.onTap});
  final Attendance attendance;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final a = attendance;
    final (tone, label) = switch (a.status) {
      AttendanceStatus.concluido => (PillTone.brand, 'Concluído'),
      AttendanceStatus.cancelado => (PillTone.crit, 'Cancelado'),
      AttendanceStatus.emAndamento => (PillTone.warn, 'Em andamento'),
    };
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  a.doctorName ?? 'Atendimento',
                  style: text.titleSmall,
                ),
              ),
              StatusPill(label, tone: tone, dense: true),
            ],
          ),
          const SizedBox(height: 4),
          Text(BrDate.dayMonth(a.createdAt), style: text.bodySmall),
          if (a.prescriptions.isNotEmpty) ...[
            AppGap.vSm,
            Row(
              children: [
                Icon(Icons.medication_outlined,
                    size: 16,
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)),
                const SizedBox(width: 6),
                Text('${a.prescriptions.length} medicamento(s)',
                    style: text.bodySmall),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

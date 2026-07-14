import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/date_format.dart';
import '../../../shared/shared.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../exams/domain/exam_request.dart';
import '../../patient/presentation/patient_providers.dart';
import '../domain/attendance.dart';
import 'widgets/prescription_card.dart';

/// Detalhe do atendimento: descrição + medicamentos prescritos + exames
/// solicitados. Reutilizado por paciente e médico (o subtítulo mostra a
/// contraparte conforme o papel).
class AttendanceDetailScreen extends ConsumerWidget {
  const AttendanceDetailScreen({super.key, required this.attendanceId});
  final String attendanceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(attendanceDetailProvider(attendanceId));
    final isDoctor = ref.watch(currentUserProvider)?.isDoctor ?? false;

    return Scaffold(
      body: SafeArea(
        child: AsyncView<Attendance>(
          value: detail,
          onRetry: () =>
              ref.invalidate(attendanceDetailProvider(attendanceId)),
          data: (a) => _content(context, a, isDoctor),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, Attendance a, bool isDoctor) {
    final text = Theme.of(context).textTheme;
    // Paciente vê o médico; médico vê o paciente.
    final counterparty = isDoctor ? a.patientName : a.doctorName;
    final subtitle = [
      BrDate.dayMonth(a.attendanceDate),
      if (counterparty != null) counterparty,
    ].join(' · ');

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        AppScreenHeader(
          title: 'Atendimento',
          subtitle: subtitle,
          showAvatar: false,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
        ),
        if (a.isDone)
          const StatusPill('Concluído · acesso restrito', tone: PillTone.brand),
        AppGap.vMd,
        if (a.description != null && a.description!.isNotEmpty) ...[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionLabel(isDoctor ? 'Descrição / conduta' : 'Descrição para você'),
                AppGap.vSm,
                Text(a.description!, style: text.bodyLarge?.copyWith(height: 1.5)),
              ],
            ),
          ),
          AppGap.vLg,
        ],
        if (a.prescriptions.isNotEmpty) ...[
          SectionLabel('Medicamentos prescritos (${a.prescriptions.length})'),
          AppGap.vMd,
          for (final p in a.prescriptions) ...[
            PrescriptionCard(prescription: p),
            AppGap.vMd,
          ],
        ] else
          Text('Nenhum medicamento prescrito neste atendimento.',
              style: text.bodySmall),
        if (a.examRequests.isNotEmpty) ...[
          AppGap.vLg,
          SectionLabel('Exames solicitados (${a.examRequests.length})'),
          AppGap.vMd,
          for (final e in a.examRequests) ...[
            _ExamRow(exam: e),
            AppGap.vMd,
          ],
        ],
      ],
    );
  }
}

/// Linha de exame solicitado (design "Exames solicitados"): ícone, nome,
/// data da solicitação e pill de status.
class _ExamRow extends StatelessWidget {
  const _ExamRow({required this.exam});
  final ExamRequest exam;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final (tone, label) = switch (exam.status) {
      ExamStatus.enviado => (PillTone.ok, 'Enviado'),
      ExamStatus.avaliado => (PillTone.brand, 'Avaliado'),
      ExamStatus.cancelado => (PillTone.crit, 'Cancelado'),
      ExamStatus.pendente => (PillTone.warn, 'Pendente'),
    };
    return AppCard(
      child: Row(
        children: [
          Icon(Icons.science_outlined, color: scheme.primary),
          AppGap.hMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(exam.name, style: text.titleSmall),
                const SizedBox(height: 2),
                Text('Solicitado · ${BrDate.dayMonth(exam.createdAt)}',
                    style: text.bodySmall),
              ],
            ),
          ),
          AppGap.hSm,
          StatusPill(label, tone: tone, dense: true),
        ],
      ),
    );
  }
}

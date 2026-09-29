import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../shared/shared.dart';
import '../../attendances/data/attendances_repository.dart';
import '../../attendances/domain/prescription.dart';
import '../../attendances/presentation/widgets/prescription_card.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../exams/data/exams_repository.dart';
import '../../exams/domain/exam_request.dart';
import '../data/doctor_providers.dart';
import '../data/local_notes_store.dart';
import 'widgets/exam_form_sheet.dart';
import 'widgets/prescription_form_sheet.dart';

/// Tela de atendimento ao paciente (lado médico).
///
/// O médico registra a conduta (que o paciente lê), prescreve medicamentos e
/// solicita exames — tudo enviado ao backend. A NOTA CLÍNICA PRIVADA nunca sai
/// do aparelho: é gravada cifrada no [LocalNotesStore] (SQLCipher).
class DoctorAttendScreen extends ConsumerStatefulWidget {
  const DoctorAttendScreen({
    super.key,
    required this.patientId,
    required this.patientName,
    this.appointmentId,
  });

  final String patientId;
  final String patientName;
  final String? appointmentId;

  @override
  ConsumerState<DoctorAttendScreen> createState() => _DoctorAttendScreenState();
}

class _DoctorAttendScreenState extends ConsumerState<DoctorAttendScreen> {
  final _diagnosis = TextEditingController();
  final _conduct = TextEditingController();
  final _privateNote = TextEditingController();

  final List<Prescription> _prescriptions = [];
  final List<ExamItemDraft> _exams = [];

  bool _saving = false;

  @override
  void dispose() {
    _diagnosis.dispose();
    _conduct.dispose();
    _privateNote.dispose();
    super.dispose();
  }

  Future<void> _addPrescription() async {
    final p = await showPrescriptionFormSheet(context);
    if (p != null) setState(() => _prescriptions.add(p));
  }

  Future<void> _addExam() async {
    final e = await showExamFormSheet(context);
    if (e != null) setState(() => _exams.add(e));
  }

  bool get _hasContent =>
      _diagnosis.text.trim().isNotEmpty ||
      _conduct.text.trim().isNotEmpty ||
      _privateNote.text.trim().isNotEmpty ||
      _prescriptions.isNotEmpty ||
      _exams.isNotEmpty;

  Future<void> _finish() async {
    final doctor = ref.read(currentUserProvider);
    if (doctor == null) return;

    if (!_hasContent) {
      AppSnackbar.warning(
          context, 'Registre ao menos a conduta ou uma prescrição.');
      return;
    }

    setState(() => _saving = true);
    try {
      // 1) Cria o atendimento e obtém o id.
      final attendance =
          await ref.read(attendancesRepositoryProvider).create(
                patientId: widget.patientId,
                professionalId: doctor.id,
                attendanceDate: DateTime.now(),
                appointmentId: widget.appointmentId,
                diagnosis: _diagnosis.text.trim(),
                treatment: _conduct.text.trim(),
              );

      // 2) Anexa as prescrições (uma a uma).
      for (final p in _prescriptions) {
        await ref
            .read(attendancesRepositoryProvider)
            .createPrescription(attendance.id, p);
      }

      // 3) Solicita os exames (uma única requisição com todos os itens).
      if (_exams.isNotEmpty) {
        await ref.read(examsRepositoryProvider).requestExams(
              patientId: widget.patientId,
              attendanceId: attendance.id,
              appointmentId: widget.appointmentId,
              items: _exams,
            );
      }

      // 4) Nota privada CIFRADA — apenas neste dispositivo.
      final note = _privateNote.text.trim();
      if (note.isNotEmpty) {
        await ref.read(localNotesStoreProvider).upsert(
              LocalNote(
                id: 'note_${attendance.id}',
                patientId: widget.patientId,
                patientName: widget.patientName,
                attendanceId: attendance.id,
                content: note,
                updatedAt: DateTime.now(),
              ),
            );
      }

      if (!mounted) return;
      AppSnackbar.success(context, 'Atendimento registrado.');
      // Substitui esta tela pelo detalhe do atendimento criado.
      context.pushReplacement('/doctor/attendances/${attendance.id}');
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppSnackbar.error(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                children: [
                  AppScreenHeader(
                    title: 'Atender paciente',
                    subtitle: widget.patientName,
                    showAvatar: false,
                    leading: IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => context.pop(),
                    ),
                  ),

                  // Avaliação clínica — diagnóstico + conduta (o paciente lê a conduta).
                  const SectionLabel('Avaliação clínica'),
                  AppGap.vMd,
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppTextField(
                          controller: _diagnosis,
                          label: 'Diagnóstico',
                          hint: 'Ex.: Dor lombar mecânica',
                          maxLines: 2,
                          minLines: 1,
                        ),
                        AppGap.vMd,
                        AppTextField(
                          controller: _conduct,
                          label: 'Conduta / orientação ao paciente',
                          hint:
                              'Este texto aparece para o paciente no atendimento.',
                          maxLines: 6,
                          minLines: 3,
                        ),
                      ],
                    ),
                  ),
                  AppGap.vLg,

                  // Nota clínica privada — cifrada, device-only.
                  _PrivateNoteCard(controller: _privateNote),
                  AppGap.vLg,

                  // Medicamentos.
                  _SectionRow(
                    label: 'Medicamentos prescritos (${_prescriptions.length})',
                    onAdd: _addPrescription,
                  ),
                  AppGap.vMd,
                  if (_prescriptions.isEmpty)
                    Text('Nenhum medicamento adicionado.',
                        style: text.bodySmall)
                  else
                    for (var i = 0; i < _prescriptions.length; i++) ...[
                      _RemovableCard(
                        onRemove: () =>
                            setState(() => _prescriptions.removeAt(i)),
                        child: PrescriptionCard(prescription: _prescriptions[i]),
                      ),
                      AppGap.vMd,
                    ],
                  AppGap.vLg,

                  // Exames.
                  _SectionRow(
                    label: 'Exames solicitados (${_exams.length})',
                    onAdd: _addExam,
                  ),
                  AppGap.vMd,
                  if (_exams.isEmpty)
                    Text('Nenhum exame solicitado.', style: text.bodySmall)
                  else
                    for (var i = 0; i < _exams.length; i++) ...[
                      _RemovableCard(
                        onRemove: () => setState(() => _exams.removeAt(i)),
                        child: _ExamDraftRow(exam: _exams[i]),
                      ),
                      AppGap.vMd,
                    ],
                ],
              ),
            ),

            // Rodapé com a ação de concluir.
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                border: Border(
                  top: BorderSide(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.08),
                  ),
                ),
              ),
              child: AppButton(
                label: 'Concluir atendimento',
                icon: Icons.lock_outline,
                loading: _saving,
                onPressed: _finish,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cabeçalho de seção com botão "Adicionar" à direita.
class _SectionRow extends StatelessWidget {
  const _SectionRow({required this.label, required this.onAdd});
  final String label;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: SectionLabel(label)),
        TextButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Adicionar'),
        ),
      ],
    );
  }
}

/// Card com nota clínica privada — destaque de cadeado e aviso de cifra.
class _PrivateNoteCard extends StatelessWidget {
  const _PrivateNoteCard({required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final health = Theme.of(context).extension<HealthColors>()!;
    final text = Theme.of(context).textTheme;
    return AppCard(
      borderColor: health.lock.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lock_outline, size: 18, color: health.lock),
              const SizedBox(width: 8),
              const SectionLabel('Nota clínica privada'),
            ],
          ),
          AppGap.vSm,
          Text(
            'Fica cifrada apenas neste aparelho. O paciente não vê e ela não '
            'é enviada ao servidor.',
            style: text.bodySmall,
          ),
          AppGap.vMd,
          AppTextField(
            controller: controller,
            label: 'Anotação',
            hint: 'Impressões, hipóteses e lembretes só seus.',
            maxLines: 6,
            minLines: 3,
          ),
        ],
      ),
    );
  }
}

/// Envolve um card com um controle "Remover" logo abaixo (sem sobrepor o
/// conteúdo do card, que já pode ter selos no canto).
class _RemovableCard extends StatelessWidget {
  const _RemovableCard({required this.child, required this.onRemove});
  final Widget child;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final health = Theme.of(context).extension<HealthColors>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        child,
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: health.crit,
              visualDensity: VisualDensity.compact,
            ),
            onPressed: onRemove,
            icon: const Icon(Icons.delete_outline, size: 18),
            label: const Text('Remover'),
          ),
        ),
      ],
    );
  }
}

/// Linha de um exame ainda não enviado (rascunho).
class _ExamDraftRow extends StatelessWidget {
  const _ExamDraftRow({required this.exam});
  final ExamItemDraft exam;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.science_outlined, color: scheme.primary),
          AppGap.hMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(exam.name, style: text.titleSmall),
                if (exam.instructions != null &&
                    exam.instructions!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(exam.instructions!, style: text.bodySmall),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../shared/shared.dart';
import '../../../attendances/domain/prescription.dart';

/// Abre o formulário de nova prescrição em um bottom sheet e devolve a
/// [Prescription] preenchida (ou null se cancelado).
Future<Prescription?> showPrescriptionFormSheet(BuildContext context) {
  return showModalBottomSheet<Prescription>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => const _PrescriptionFormSheet(),
  );
}

class _PrescriptionFormSheet extends StatefulWidget {
  const _PrescriptionFormSheet();

  @override
  State<_PrescriptionFormSheet> createState() => _PrescriptionFormSheetState();
}

class _PrescriptionFormSheetState extends State<_PrescriptionFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _medication = TextEditingController();
  final _dosage = TextEditingController();
  final _frequency = TextEditingController();
  final _duration = TextEditingController();
  final _instructions = TextEditingController();

  @override
  void dispose() {
    _medication.dispose();
    _dosage.dispose();
    _frequency.dispose();
    _duration.dispose();
    _instructions.dispose();
    super.dispose();
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Campo obrigatório' : null;

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      Prescription(
        medication: _medication.text.trim(),
        dosage: _dosage.text.trim(),
        frequency: _frequency.text.trim(),
        duration: _duration.text.trim(),
        instructions: _instructions.text.trim().isEmpty
            ? null
            : _instructions.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Novo medicamento', style: text.titleLarge),
            AppGap.vLg,
            AppTextField(
              controller: _medication,
              label: 'Medicamento e concentração',
              hint: 'Ibuprofeno 600 mg',
              validator: _required,
              textInputAction: TextInputAction.next,
            ),
            AppGap.vMd,
            AppTextField(
              controller: _dosage,
              label: 'Quantidade por dose',
              hint: '1 comprimido',
              validator: _required,
              textInputAction: TextInputAction.next,
            ),
            AppGap.vMd,
            AppTextField(
              controller: _frequency,
              label: 'Frequência',
              hint: '8 em 8 horas',
              validator: _required,
              textInputAction: TextInputAction.next,
            ),
            AppGap.vMd,
            AppTextField(
              controller: _duration,
              label: 'Duração',
              hint: '7 dias',
              validator: _required,
              textInputAction: TextInputAction.next,
            ),
            AppGap.vMd,
            AppTextField(
              controller: _instructions,
              label: 'Modo de uso (opcional)',
              hint: 'Via oral, após as refeições',
              maxLines: 3,
              minLines: 1,
            ),
            AppGap.vLg,
            AppButton(
              label: 'Adicionar medicamento',
              icon: Icons.add,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../shared/shared.dart';
import '../../../exams/domain/exam_request.dart';

/// Abre o formulário de solicitação de exame e devolve o [ExamItemDraft]
/// preenchido (ou null se cancelado).
Future<ExamItemDraft?> showExamFormSheet(BuildContext context) {
  return showModalBottomSheet<ExamItemDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => const _ExamFormSheet(),
  );
}

class _ExamFormSheet extends StatefulWidget {
  const _ExamFormSheet();

  @override
  State<_ExamFormSheet> createState() => _ExamFormSheetState();
}

class _ExamFormSheetState extends State<_ExamFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _instructions = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _instructions.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      ExamItemDraft(
        name: _name.text.trim(),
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
            Text('Solicitar exame', style: text.titleLarge),
            AppGap.vLg,
            AppTextField(
              controller: _name,
              label: 'Nome do exame',
              hint: 'Raio-X lombar',
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Campo obrigatório' : null,
              textInputAction: TextInputAction.next,
            ),
            AppGap.vMd,
            AppTextField(
              controller: _instructions,
              label: 'Instruções (opcional)',
              hint: 'Ex.: em jejum de 8 horas',
              maxLines: 3,
              minLines: 1,
            ),
            AppGap.vLg,
            AppButton(
              label: 'Adicionar exame',
              icon: Icons.add,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

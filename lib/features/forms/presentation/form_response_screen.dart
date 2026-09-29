import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../shared/shared.dart';
import '../../patient/presentation/patient_providers.dart';
import '../data/forms_repository.dart';
import '../domain/pain_form.dart';
import 'forms_providers.dart';
import 'widgets/option_chip.dart';

/// Rótulo qualitativo da intensidade de dor (0–10).
String painLabel(int v) {
  if (v <= 0) return 'sem dor';
  if (v <= 3) return 'dor leve';
  if (v <= 6) return 'dor moderada';
  if (v <= 9) return 'dor forte';
  return 'dor máxima';
}

/// Responder um formulário de dor — wizard de uma pergunta por página
/// (design `responder_formulario.png`). Barra de progresso, Voltar/Continuar.
class FormResponseScreen extends ConsumerStatefulWidget {
  const FormResponseScreen({super.key, required this.formId});
  final String formId;

  @override
  ConsumerState<FormResponseScreen> createState() => _FormResponseScreenState();
}

class _FormResponseScreenState extends ConsumerState<FormResponseScreen> {
  final Map<String, dynamic> _answers = {};
  int _index = 0;
  bool _showError = false;
  bool _submitting = false;

  bool _isAnswered(FormQuestion q) {
    final v = _answers[q.id];
    if (v == null) return false;
    if (v is String) return v.trim().isNotEmpty;
    if (v is List) return v.isNotEmpty;
    return true;
  }

  Future<void> _next(PainForm form) async {
    final q = form.questions[_index];
    if (q.required && !_isAnswered(q)) {
      setState(() => _showError = true);
      return;
    }
    if (_index < form.questions.length - 1) {
      setState(() {
        _index++;
        _showError = false;
      });
    } else {
      await _submit(form);
    }
  }

  void _back() {
    if (_index == 0) {
      context.pop();
    } else {
      setState(() {
        _index--;
        _showError = false;
      });
    }
  }

  Future<void> _submit(PainForm form) async {
    setState(() => _submitting = true);
    try {
      await ref.read(formsRepositoryProvider).submit(form.id, _answers);
      ref.invalidate(myFormsProvider);
      ref.invalidate(currentPainLevelProvider);
      if (!mounted) return;
      AppSnackbar.success(context, 'Formulário enviado. Obrigado!');
      context.pop();
    } on ApiException catch (e) {
      if (mounted) AppSnackbar.error(context, e.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(formDetailProvider(widget.formId));
    return Scaffold(
      body: SafeArea(
        child: AsyncView<PainForm>(
          value: form,
          onRetry: () => ref.invalidate(formDetailProvider(widget.formId)),
          data: (f) => f.questions.isEmpty
              ? const EmptyState(
                  icon: Icons.assignment_outlined,
                  title: 'Formulário sem perguntas',
                )
              : _buildWizard(context, f),
        ),
      ),
    );
  }

  Widget _buildWizard(BuildContext context, PainForm form) {
    final total = form.questions.length;
    final q = form.questions[_index];
    final isLast = _index == total - 1;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            children: [
              AppScreenHeader(
                title: form.title,
                subtitle: 'Pergunta ${_index + 1} de $total',
                showAvatar: false,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: _back,
                ),
              ),
              _ProgressBar(current: _index + 1, total: total),
              AppGap.vLg,
              _QuestionCard(
                question: q,
                value: _answers[q.id],
                showError: _showError && q.required && !_isAnswered(q),
                onChanged: (v) => setState(() {
                  _answers[q.id] = v;
                  _showError = false;
                }),
              ),
            ],
          ),
        ),
        _BottomBar(
          isLast: isLast,
          submitting: _submitting,
          onBack: _back,
          onNext: () => _next(form),
        ),
      ],
    );
  }
}

/// Barra de progresso segmentada em vermelho (design).
class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.current, required this.total});
  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final crit = Theme.of(context).extension<HealthColors>()!.crit;
    final empty = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.10);
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: List.generate(total, (i) {
          final filled = i < current;
          return Expanded(
            child: Container(
              height: 12,
              margin: EdgeInsets.only(right: i == total - 1 ? 0 : 5),
              decoration: BoxDecoration(
                color: filled ? crit : empty,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.question,
    required this.value,
    required this.onChanged,
    required this.showError,
  });

  final FormQuestion question;
  final dynamic value;
  final ValueChanged<dynamic> onChanged;
  final bool showError;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final crit = Theme.of(context).extension<HealthColors>()!.crit;

    return AppCard(
      borderColor: showError ? crit.withValues(alpha: 0.6) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (question.section != null) ...[
            SectionLabel(question.section!),
            AppGap.vSm,
          ],
          Text(question.label,
              style: text.titleMedium
                  ?.copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
          AppGap.vMd,
          _input(context),
          if (showError) ...[
            AppGap.vSm,
            Text('Campo obrigatório',
                style: text.bodySmall?.copyWith(color: crit)),
          ],
        ],
      ),
    );
  }

  Widget _input(BuildContext context) {
    switch (question.type) {
      case QuestionType.multipleChoice:
        if (question.isScale) return _scaleInput(context);
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final o in question.options)
              OptionChip(
                label: o,
                selected: value == o,
                onTap: () => onChanged(o),
              ),
          ],
        );
      case QuestionType.checkboxes:
        final selected = (value as List?)?.cast<String>() ?? const [];
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final o in question.options)
              OptionChip(
                label: o,
                selected: selected.contains(o),
                onTap: () {
                  final next = List<String>.from(selected);
                  next.contains(o) ? next.remove(o) : next.add(o);
                  onChanged(next);
                },
              ),
          ],
        );
      case QuestionType.shortText:
        return _TextField(
          value: value,
          onChanged: onChanged,
          multiline: false,
        );
      case QuestionType.paragraph:
        return _TextField(
          value: value,
          onChanged: onChanged,
          multiline: true,
        );
    }
  }

  Widget _scaleInput(BuildContext context) {
    final v = (value is int)
        ? value as int
        : (int.tryParse(value?.toString() ?? '') ?? 0);
    final crit = Theme.of(context).extension<HealthColors>()!.crit;
    final maxVal = question.options
        .map((o) => int.tryParse(o) ?? 0)
        .fold(0, (int a, int b) => a > b ? a : b);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PainScale(
          value: v,
          max: maxVal > 0 ? maxVal : 10,
          onChanged: (n) => onChanged(n),
        ),
        AppGap.vMd,
        Row(
          children: [
            Text('Selecionado',
                style: Theme.of(context).textTheme.bodyMedium),
            const Spacer(),
            Text('$v · ${painLabel(v)}',
                style: TextStyle(color: crit, fontWeight: FontWeight.w700)),
          ],
        ),
      ],
    );
  }
}

class _TextField extends StatefulWidget {
  const _TextField({
    required this.value,
    required this.onChanged,
    required this.multiline,
  });
  final dynamic value;
  final ValueChanged<dynamic> onChanged;
  final bool multiline;
  @override
  State<_TextField> createState() => _TextFieldState();
}

class _TextFieldState extends State<_TextField> {
  late final _c = TextEditingController(text: widget.value?.toString() ?? '');
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppTextField(
        controller: _c,
        label: 'Sua resposta',
        maxLines: widget.multiline ? 4 : 1,
        minLines: widget.multiline ? 2 : 1,
        onChanged: widget.onChanged,
      );
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.isLast,
    required this.submitting,
    required this.onBack,
    required this.onNext,
  });
  final bool isLast;
  final bool submitting;
  final VoidCallback onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(
          top: BorderSide(color: scheme.onSurface.withValues(alpha: 0.08)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: AppButton.secondary(label: 'Voltar', onPressed: onBack),
          ),
          AppGap.hMd,
          Expanded(
            flex: 2,
            child: AppButton(
              label: isLast ? 'Enviar' : 'Continuar',
              loading: submitting,
              onPressed: onNext,
            ),
          ),
        ],
      ),
    );
  }
}

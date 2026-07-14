import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../shared/shared.dart';
import '../../auth/presentation/auth_controller.dart';

/// Perfil do profissional: dados básicos + dados de médico + locais de
/// atendimento (`PATCH /auth/profile`). Os locais ficam disponíveis para o
/// admin ao agendar consultas presenciais.
class DoctorProfileScreen extends ConsumerStatefulWidget {
  const DoctorProfileScreen({super.key});

  @override
  ConsumerState<DoctorProfileScreen> createState() =>
      _DoctorProfileScreenState();
}

class _DoctorProfileScreenState extends ConsumerState<DoctorProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  late final TextEditingController _crm;
  late final TextEditingController _especialidade;
  final List<TextEditingController> _locais = [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final u = ref.read(currentUserProvider);
    _name = TextEditingController(text: u?.name ?? '');
    _email = TextEditingController(text: u?.email ?? '');
    _phone = TextEditingController(text: u?.phone ?? '');
    _crm = TextEditingController(text: u?.crm ?? '');
    _especialidade = TextEditingController(text: u?.especialidade ?? '');
    for (final l in u?.locaisAtendimento ?? const <String>[]) {
      _locais.add(TextEditingController(text: l));
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _crm.dispose();
    _especialidade.dispose();
    for (final c in _locais) {
      c.dispose();
    }
    super.dispose();
  }

  void _addLocal() {
    setState(() => _locais.add(TextEditingController()));
  }

  void _removeLocal(int index) {
    setState(() {
      _locais.removeAt(index).dispose();
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final locais = _locais
          .map((c) => c.text.trim())
          .where((t) => t.isNotEmpty)
          .toList();
      await ref.read(authControllerProvider.notifier).updateProfile({
        'name': _name.text.trim(),
        'email': _email.text.trim(),
        'phone': _phone.text.trim(),
        'crm': _crm.text.trim(),
        'especialidade': _especialidade.text.trim(),
        'locaisAtendimento': locais,
      });
      if (mounted) AppSnackbar.success(context, 'Perfil atualizado.');
    } on ApiException catch (e) {
      if (mounted) AppSnackbar.error(context, e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          const AppScreenHeader(
            title: 'Configurações',
            subtitle: 'Perfil e locais de atendimento',
            showAvatar: false,
          ),
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 38,
                  backgroundColor: scheme.primary.withValues(alpha: 0.14),
                  child: Text(
                    user?.initials ?? '?',
                    style: TextStyle(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 26,
                    ),
                  ),
                ),
                AppGap.vSm,
                Text('CPF ${user?.cpf ?? ''}', style: text.bodySmall),
              ],
            ),
          ),
          AppGap.vXl,
          AppTextField(
            controller: _name,
            label: 'Nome completo',
            textInputAction: TextInputAction.next,
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Informe seu nome' : null,
          ),
          AppGap.vMd,
          AppTextField(
            controller: _email,
            label: 'E-mail',
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: (v) {
              final t = (v ?? '').trim();
              if (t.isEmpty) return 'Informe seu e-mail';
              if (!t.contains('@')) return 'E-mail inválido';
              return null;
            },
          ),
          AppGap.vMd,
          AppTextField(
            controller: _phone,
            label: 'Telefone',
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9()+\- ]')),
            ],
          ),
          AppGap.vMd,
          AppTextField(
            controller: _crm,
            label: 'CRM',
            textInputAction: TextInputAction.next,
          ),
          AppGap.vMd,
          AppTextField(
            controller: _especialidade,
            label: 'Especialidade',
            textInputAction: TextInputAction.next,
          ),
          AppGap.vXl,
          Row(
            children: [
              Expanded(
                child: Text('Locais de atendimento', style: text.titleSmall),
              ),
              IconButton(
                onPressed: _addLocal,
                icon: const Icon(Icons.add),
                tooltip: 'Adicionar local',
              ),
            ],
          ),
          Text(
            'Unidades/endereços onde você atende. Ficam disponíveis ao agendar consultas presenciais.',
            style: text.bodySmall?.copyWith(color: scheme.outline),
          ),
          AppGap.vSm,
          if (_locais.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Nenhum local cadastrado.',
                style: text.bodyMedium?.copyWith(color: scheme.outline),
              ),
            ),
          for (var i = 0; i < _locais.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _locais[i],
                      label: 'Local ${i + 1}',
                      hint: 'Ex.: UBS Central - Rua X, 123',
                    ),
                  ),
                  IconButton(
                    onPressed: () => _removeLocal(i),
                    icon: Icon(Icons.delete_outline, color: scheme.error),
                    tooltip: 'Remover',
                  ),
                ],
              ),
            ),
          AppGap.vXl,
          AppButton(label: 'Salvar', loading: _saving, onPressed: _save),
          AppGap.vMd,
          AppButton.secondary(
            label: 'Sair da conta',
            onPressed: () => ref.read(authControllerProvider.notifier).logout(),
          ),
        ],
      ),
    );
  }
}

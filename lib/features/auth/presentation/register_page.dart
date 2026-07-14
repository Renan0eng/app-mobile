import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../shared/shared.dart';
import '../data/auth_repository.dart';
import '../domain/grupo.dart';
import 'auth_controller.dart';
import 'widgets/auth_field.dart';
import 'widgets/role_segmented.dart';

final gruposProvider = FutureProvider<List<Grupo>>((ref) {
  return ref.watch(authRepositoryProvider).fetchGrupos();
});

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _form1 = GlobalKey<FormState>();
  final _form2 = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _cpf = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _email = TextEditingController();
  final _confirm = TextEditingController();
  final _birth = TextEditingController();

  RegisterRole _role = RegisterRole.paciente;
  DateTime? _birthDate;
  int? _grupoId;
  int _step = 0;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _cpf.dispose();
    _phone.dispose();
    _password.dispose();
    _email.dispose();
    _confirm.dispose();
    _birth.dispose();
    super.dispose();
  }

  void _back() {
    if (_step == 0) {
      context.pop();
    } else {
      setState(() => _step = 0);
    }
  }

  void _continue() {
    if (!_form1.currentState!.validate()) return;
    if (_birthDate == null) {
      AppSnackbar.warning(context, 'Informe a data de nascimento.');
      return;
    }
    if (_grupoId == null) {
      AppSnackbar.warning(context, 'Selecione a unidade de saúde.');
      return;
    }
    setState(() => _step = 1);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 25),
      firstDate: DateTime(now.year - 120),
      lastDate: now,
      helpText: 'Data de nascimento',
    );
    if (picked != null) {
      setState(() => _birthDate = picked);
      _birth.text = _formatDate(picked);
    }
  }

  Future<void> _submit() async {
    if (!_form2.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await ref.read(authControllerProvider.notifier).register(
            name: _name.text.trim(),
            email: _email.text.trim(),
            cpf: _cpf.text,
            password: _password.text,
            type: _role == RegisterRole.profissional ? 'MEDICO' : 'PACIENTE',
            phone: _phone.text.replaceAll(RegExp(r'\D'), ''),
            birthDate: _birthDate,
            grupoId: _grupoId,
          );
      // Redirect do go_router encaminha para a casa do papel.
    } on ApiException catch (e) {
      if (mounted) AppSnackbar.error(context, e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                children: [
                  AppScreenHeader(
                    title: 'Criar conta',
                    dense: true,
                    subtitle: _step == 0
                        ? 'Passo 1 de 2 · seus dados'
                        : 'Passo 2 de 2 · acesso',
                    showAvatar: false,
                    leading: IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: _back,
                    ),
                  ),
                  if (_step == 0) _stepOne() else _stepTwo(),
                ],
              ),
            ),
            _BottomButton(
              label: _step == 0 ? 'Continuar' : 'Criar conta',
              loading: _loading,
              onPressed: _step == 0 ? _continue : _submit,
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepOne() {
    return Form(
      key: _form1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RoleSegmented(
            value: _role,
            onChanged: (r) => setState(() => _role = r),
          ),
          const SizedBox(height: 20),
          AuthField(
            label: 'Nome completo',
            controller: _name,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            validator: (v) =>
                (v == null || v.trim().length < 3) ? 'Informe seu nome' : null,
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AuthField(
                  label: 'CPF',
                  controller: _cpf,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(11),
                  ],
                  validator: (v) {
                    final d = (v ?? '').replaceAll(RegExp(r'\D'), '');
                    if (d.length != 11) return 'CPF inválido';
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AuthField(
                  label: 'Nascimento',
                  readOnly: true,
                  onTap: _pickDate,
                  controller: _birth,
                  hint: 'dd/mm/aaaa',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AuthField(
            label: 'Celular (com DDD)',
            controller: _phone,
            keyboardType: TextInputType.phone,
            inputFormatters: [PhoneBrFormatter()],
            validator: (v) {
              final d = (v ?? '').replaceAll(RegExp(r'\D'), '');
              if (d.length < 10) return 'Telefone inválido';
              return null;
            },
          ),
          const SizedBox(height: 16),
          _GrupoDropdown(
            value: _grupoId,
            onChanged: (v) => setState(() => _grupoId = v),
          ),
          const SizedBox(height: 16),
          AuthField(
            label: 'Senha',
            controller: _password,
            obscure: true,
            validator: (v) => (v == null || v.length < 6)
                ? 'Mínimo de 6 caracteres'
                : null,
          ),
        ],
      ),
    );
  }

  Widget _stepTwo() {
    final isPro = _role == RegisterRole.profissional;
    return Form(
      key: _form2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isPro) ...[
            InfoBanner(
              label: 'Cadastro profissional',
              tone: PillToneLike.info,
              child: Row(
                children: [
                  Icon(Icons.badge_outlined,
                      color: Theme.of(context).extension<HealthColors>()!.info),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'CRM e especialidade são confirmados após a aprovação, em Configurações.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
          AuthField(
            label: 'E-mail',
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: (v) {
              final t = (v ?? '').trim();
              if (t.isEmpty) return 'Informe seu e-mail';
              if (!t.contains('@') || !t.contains('.')) return 'E-mail inválido';
              return null;
            },
          ),
          const SizedBox(height: 16),
          AuthField(
            label: 'Confirmar senha',
            controller: _confirm,
            obscure: true,
            validator: (v) =>
                v != _password.text ? 'As senhas não coincidem' : null,
          ),
          const SizedBox(height: 12),
          Text(
            'Ao criar a conta você concorda com o uso dos seus dados para '
            'atendimento na rede pública de Paranavaí.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
}

class _GrupoDropdown extends ConsumerWidget {
  const _GrupoDropdown({required this.value, required this.onChanged});
  final int? value;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(gruposProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('Unidade de saúde'),
        const SizedBox(height: 8),
        async.when(
          loading: () => const LinearProgressIndicator(),
          error: (e, _) => Text('Erro ao carregar unidades',
              style: TextStyle(color: Theme.of(context).colorScheme.error)),
          data: (grupos) => DropdownButtonFormField<int>(
            value: value,
            isExpanded: true,
            hint: const Text('Selecione'),
            items: [
              for (final g in grupos)
                DropdownMenuItem(value: g.idGrupo, child: Text(g.nome)),
            ],
            onChanged: (v) => onChanged(v),
          ),
        ),
      ],
    );
  }
}

class _BottomButton extends StatelessWidget {
  const _BottomButton({
    required this.label,
    required this.loading,
    required this.onPressed,
  });
  final String label;
  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(
          top: BorderSide(color: scheme.onSurface.withValues(alpha: 0.08)),
        ),
      ),
      child: AppButton(label: label, loading: loading, onPressed: onPressed),
    );
  }
}

/// Formata telefone BR: (44) 99999-9999.
class PhoneBrFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final d = digits.length > 11 ? digits.substring(0, 11) : digits;
    final buf = StringBuffer();
    for (var i = 0; i < d.length; i++) {
      if (i == 0) buf.write('(');
      if (i == 2) buf.write(') ');
      if (i == 7) buf.write('-');
      buf.write(d[i]);
    }
    final text = buf.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

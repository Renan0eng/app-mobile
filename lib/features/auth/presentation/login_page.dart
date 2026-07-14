import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../shared/shared.dart';
import '../data/auth_repository.dart';
import 'auth_controller.dart';
import 'widgets/auth_field.dart';
import 'widgets/brand_logo.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _cpf = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _cpf.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .login(cpf: _cpf.text, password: _password.text);
      // O redirect do go_router leva para a casa do papel automaticamente.
    } on ApiException catch (e) {
      if (mounted) AppSnackbar.error(context, e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _forgotPassword() async {
    final emailController = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Recuperar senha'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Informe seu e-mail para enviarmos as instruções.'),
            const SizedBox(height: 12),
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'E-mail'),
            ),
          ],
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Enviar')),
        ],
      ),
    );
    if (ok == true) {
      final email = emailController.text.trim();
      try {
        await ref.read(authRepositoryProvider).forgotPassword(email);
        if (mounted) {
          AppSnackbar.success(context, 'Se o e-mail existir, enviamos as instruções.');
        }
      } on ApiException catch (e) {
        if (mounted) AppSnackbar.error(context, e.message);
      }
    }
    emailController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 12),
                          const Center(child: BrandLogo(size: 64)),
                          const SizedBox(height: 18),
                          Center(
                              child: Text('PVAI Sem Dor',
                                  style: text.headlineMedium)),
                          const SizedBox(height: 4),
                          Center(
                            child: Text('Prefeitura de Paranavaí · UNIPAR',
                                style: text.bodyMedium),
                          ),
                          const SizedBox(height: 36),
                          AuthField(
                            label: 'CPF ou Cartão SUS',
                            controller: _cpf,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(15),
                            ],
                            textInputAction: TextInputAction.next,
                            validator: (v) {
                              final d = (v ?? '').replaceAll(RegExp(r'\D'), '');
                              if (d.length < 11) return 'Informe um CPF válido';
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          AuthField(
                            label: 'Senha',
                            controller: _password,
                            obscure: true,
                            textInputAction: TextInputAction.done,
                            validator: (v) => (v == null || v.isEmpty)
                                ? 'Informe sua senha'
                                : null,
                          ),
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: _forgotPassword,
                              style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(0, 36),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap),
                              child: Text('Esqueci minha senha',
                                  style: text.bodyMedium?.copyWith(
                                      color: scheme.primary,
                                      fontWeight: FontWeight.w600)),
                            ),
                          ),
                          const SizedBox(height: 14),
                          AppButton(
                            label: 'Entrar',
                            loading: _loading,
                            onPressed: _submit,
                          ),
                          const SizedBox(height: 18),
                          _OrDivider(),
                          const SizedBox(height: 18),
                          AppButton.secondary(
                            label: 'Entrar com gov.br',
                            onPressed: () => AppSnackbar.info(
                                context, 'Login com gov.br em breve.'),
                          ),
                          const Spacer(),
                          const SizedBox(height: 16),
                          Center(
                            child: GestureDetector(
                              onTap: () => context.push('/auth/register'),
                              child: RichText(
                                text: TextSpan(
                                  style: text.bodyMedium,
                                  children: [
                                    const TextSpan(text: 'Ainda não tem conta? '),
                                    TextSpan(
                                      text: 'Cadastre-se',
                                      style: TextStyle(
                                          color: scheme.primary,
                                          fontWeight: FontWeight.w700),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final line = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.12);
    return Row(
      children: [
        Expanded(child: Divider(color: line, thickness: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text('ou', style: Theme.of(context).textTheme.bodySmall),
        ),
        Expanded(child: Divider(color: line, thickness: 1)),
      ],
    );
  }
}

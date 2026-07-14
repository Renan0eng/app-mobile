import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/shared.dart';
import '../../patient/presentation/patient_providers.dart';
import '../domain/pain_form.dart';

/// Lista de formulários de dor atribuídos ao paciente.
class FormsListScreen extends ConsumerWidget {
  const FormsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final forms = ref.watch(myFormsProvider);

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(myFormsProvider),
      child: AsyncView<List<FormSummary>>(
        value: forms,
        onRetry: () => ref.invalidate(myFormsProvider),
        data: (list) {
          if (list.isEmpty) {
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                _Header(),
                SizedBox(height: 60),
                EmptyState(
                  icon: Icons.assignment_turned_in_outlined,
                  title: 'Nenhum formulário',
                  message: 'Quando o médico atribuir uma avaliação, ela aparece aqui.',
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
              if (i == 0) return const _Header();
              final f = list[i - 1];
              return _FormCard(
                form: f,
                onTap: () => context.push('/patient/forms/${f.id}'),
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
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.only(bottom: AppGap.xs),
        child: AppScreenHeader(
          title: 'Formulários',
          subtitle: 'Avaliações de dor',
        ),
      );
}

class _FormCard extends StatelessWidget {
  const _FormCard({required this.form, required this.onTap});
  final FormSummary form;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(form.title, style: text.titleMedium),
                if (form.description != null) ...[
                  const SizedBox(height: 4),
                  Text(form.description!,
                      style: text.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
                AppGap.vSm,
                StatusPill(
                  form.answered ? 'Respondido' : 'Pendente',
                  tone: form.answered ? PillTone.ok : PillTone.warn,
                  dense: true,
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right,
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4)),
        ],
      ),
    );
  }
}

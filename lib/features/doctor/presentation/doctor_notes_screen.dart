import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/date_format.dart';
import '../../../shared/shared.dart';
import '../data/doctor_providers.dart';
import '../data/local_notes_store.dart';

/// Aba "Minhas notas" do médico — lista as notas clínicas privadas gravadas
/// CIFRADAS neste aparelho (SQLCipher). Nunca sobem ao servidor.
class DoctorNotesScreen extends ConsumerStatefulWidget {
  const DoctorNotesScreen({super.key});

  @override
  ConsumerState<DoctorNotesScreen> createState() => _DoctorNotesScreenState();
}

class _DoctorNotesScreenState extends ConsumerState<DoctorNotesScreen> {
  late Future<List<LocalNote>> _future;

  @override
  void initState() {
    super.initState();
    _future = ref.read(localNotesStoreProvider).all();
  }

  Future<void> _refresh() async {
    setState(() => _future = ref.read(localNotesStoreProvider).all());
    await _future;
  }

  Future<void> _confirmDelete(LocalNote note) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Excluir nota?',
      message: 'A nota de ${note.patientName} será apagada deste aparelho. '
          'Não há como recuperar.',
      confirmLabel: 'Excluir',
      destructive: true,
    );
    if (!ok) return;
    await ref.read(localNotesStoreProvider).delete(note.id);
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final health = Theme.of(context).extension<HealthColors>()!;
    return RefreshIndicator(
      onRefresh: _refresh,
      child: FutureBuilder<List<LocalNote>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final notes = snap.data ?? const [];
          if (notes.isEmpty) {
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 80),
                EmptyState(
                  icon: Icons.lock_outline,
                  title: 'Nenhuma nota privada',
                  message:
                      'Suas anotações clínicas cifradas aparecem aqui, só '
                      'neste aparelho.',
                ),
              ],
            );
          }
          return ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            itemCount: notes.length,
            separatorBuilder: (_, __) => AppGap.vMd,
            itemBuilder: (_, i) {
              final n = notes[i];
              return AppCard(
                borderColor: health.lock.withValues(alpha: 0.35),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.lock, size: 16, color: health.lock),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            n.patientName,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: Icon(Icons.delete_outline,
                              size: 20, color: health.crit),
                          tooltip: 'Excluir',
                          onPressed: () => _confirmDelete(n),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(n.content,
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(height: 1.4)),
                    AppGap.vSm,
                    Text('Atualizada · ${BrDate.dayMonthTime(n.updatedAt)}',
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

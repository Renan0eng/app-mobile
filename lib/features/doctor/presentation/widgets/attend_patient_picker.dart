import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../shared/shared.dart';
import '../../../appointments/data/appointments_repository.dart';
import '../../../appointments/domain/appointment.dart';

/// Abre o seletor de paciente para iniciar um atendimento.
///
/// Lista os agendamentos do médico (escopo por Bearer) — cada um traz o
/// paciente e vincula o atendimento à consulta escolhida.
Future<void> showAttendPatientPicker(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => const _AttendPatientPicker(),
  );
}

class _AttendPatientPicker extends ConsumerStatefulWidget {
  const _AttendPatientPicker();

  @override
  ConsumerState<_AttendPatientPicker> createState() =>
      _AttendPatientPickerState();
}

class _AttendPatientPickerState extends ConsumerState<_AttendPatientPicker> {
  late Future<List<Appointment>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Appointment>> _load() async {
    final all = await ref.read(appointmentsRepositoryProvider).list();
    final visible = all
        .where((a) => a.status != AppointmentStatus.cancelado)
        .toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return visible;
  }

  void _openAttend(Appointment a) {
    Navigator.of(context).pop();
    final location = Uri(
      path: '/doctor/attend',
      queryParameters: {
        'patientId': a.patientId,
        'patientName': a.patientName ?? 'Paciente',
        'appointmentId': a.id,
      },
    ).toString();
    context.push(location);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Atender paciente', style: text.titleLarge),
          const SizedBox(height: 4),
          Text('Escolha a consulta agendada', style: text.bodySmall),
          AppGap.vLg,
          Flexible(
            child: FutureBuilder<List<Appointment>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snap.hasError) {
                  final msg = snap.error is ApiException
                      ? (snap.error as ApiException).message
                      : 'Não foi possível carregar a agenda.';
                  return EmptyState(
                    icon: Icons.error_outline,
                    title: 'Erro ao carregar',
                    message: msg,
                    actionLabel: 'Tentar novamente',
                    onAction: () => setState(() => _future = _load()),
                  );
                }
                final items = snap.data ?? const [];
                if (items.isEmpty) {
                  return const EmptyState(
                    icon: Icons.event_busy_outlined,
                    title: 'Sem agendamentos',
                    message: 'Os pacientes agendados aparecem aqui.',
                  );
                }
                return ListView.separated(
                  shrinkWrap: true,
                  itemCount: items.length,
                  separatorBuilder: (_, __) => AppGap.vSm,
                  itemBuilder: (_, i) {
                    final a = items[i];
                    return AppCard(
                      onTap: () => _openAttend(a),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(a.patientName ?? 'Paciente',
                                    style: text.titleSmall),
                                const SizedBox(height: 2),
                                Text(
                                  '${BrDate.weekdayLong(a.scheduledAt)} · '
                                  '${a.isRemote ? 'remoto' : 'presencial'}',
                                  style: text.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

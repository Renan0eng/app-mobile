import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/date_format.dart';
import '../../../shared/shared.dart';
import '../../appointments/domain/appointment.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../forms/domain/pain_form.dart';
import 'patient_providers.dart';

/// Início do paciente: próximo atendimento, formulário pendente e nível de dor.
class PatientHomeScreen extends ConsumerWidget {
  const PatientHomeScreen({super.key, this.onOpenForms});

  final VoidCallback? onOpenForms;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final firstName = (user?.name ?? '').trim().split(' ').first;
    final nextAppt = ref.watch(nextAppointmentProvider);
    final pendingForm = ref.watch(pendingFormProvider);
    final painLevel = ref.watch(currentPainLevelProvider);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(nextAppointmentProvider);
        ref.invalidate(myFormsProvider);
        ref.invalidate(currentPainLevelProvider);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          AppScreenHeader(
            title: firstName.isEmpty ? 'Olá' : 'Olá, $firstName',
            subtitle: user?.unidadeSaude ?? 'Paranavaí Sem Dor',
          ),
          nextAppt.when(
            data: (a) => a == null
                ? const _NoAppointmentBanner()
                : _NextAppointmentBanner(appointment: a),
            loading: () => const _BannerSkeleton(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          AppGap.vMd,
          pendingForm.when(
            data: (f) => f == null
                ? const SizedBox.shrink()
                : _PendingFormCard(
                    form: f,
                    onRespond: () => context.push('/patient/forms/${f.id}'),
                  ),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          pendingForm.maybeWhen(
            data: (f) => f == null ? const SizedBox.shrink() : AppGap.vMd,
            orElse: () => const SizedBox.shrink(),
          )
        ],
      ),
    );
  }
}

class _NextAppointmentBanner extends StatelessWidget {
  const _NextAppointmentBanner({required this.appointment});
  final Appointment appointment;

  @override
  Widget build(BuildContext context) {
    final doctor = appointment.doctorName ?? 'Profissional a confirmar';
    final when = BrDate.weekdayLong(appointment.scheduledAt);
    final mode = appointment.isRemote ? 'remoto' : 'presencial';
    return InfoBanner(
      label: 'PRÓXIMO ATENDIMENTO',
      filled: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PRÓXIMO ATENDIMENTO',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            doctor,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontFamily: 'serif',
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$when · $mode',
            style: const TextStyle(color: Colors.white, fontSize: 15),
          ),
        ],
      ),
    );
  }
}

class _NoAppointmentBanner extends StatelessWidget {
  const _NoAppointmentBanner();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Icon(Icons.event_available_outlined,
              color: Theme.of(context).colorScheme.primary),
          AppGap.hMd,
          Expanded(
            child: Text('Nenhum atendimento agendado no momento.',
                style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

class _BannerSkeleton extends StatelessWidget {
  const _BannerSkeleton();
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 116,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.10),
        borderRadius: AppRadius.cardR,
      ),
    );
  }
}

class _PendingFormCard extends StatelessWidget {
  const _PendingFormCard({required this.form, required this.onRespond});
  final FormSummary form;
  final VoidCallback onRespond;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final mins = form.estimatedMinutes;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel('Formulário pendente'),
          AppGap.vSm,
          Text(form.title,
              style: text.titleMedium
                  ?.copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(
            form.description ??
                'Leva ~${mins ?? 3} min. Ajuda o médico a acompanhar sua evolução.',
            style: text.bodyMedium,
          ),
          AppGap.vMd,
          Align(
            alignment: Alignment.centerLeft,
            child: AppButton(
              label: 'Responder agora',
              onPressed: onRespond,
              expand: false,
            ),
          ),
        ],
      ),
    );
  }
}

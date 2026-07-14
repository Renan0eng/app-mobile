import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/utils/date_format.dart';
import '../../../shared/shared.dart';
import '../../patient/presentation/patient_providers.dart';
import '../data/exams_repository.dart';
import '../domain/exam_request.dart';

/// Envio de resultados de exames solicitados (vinculados ao retorno).
class SendExamsScreen extends ConsumerStatefulWidget {
  const SendExamsScreen({super.key, this.appointmentId});

  final String? appointmentId;

  @override
  ConsumerState<SendExamsScreen> createState() => _SendExamsScreenState();
}

class _SendExamsScreenState extends ConsumerState<SendExamsScreen> {
  final Map<String, PlatformFile> _attached = {};
  bool _sending = false;

  Future<void> _pick(ExamRequest exam) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
      withData: false,
    );
    final files = result?.files ?? const [];
    if (files.isNotEmpty && files.first.path != null) {
      setState(() => _attached[exam.id] = files.first);
    }
  }

  Future<void> _sendAll() async {
    if (_attached.isEmpty) {
      AppSnackbar.warning(context, 'Anexe ao menos um resultado.');
      return;
    }
    setState(() => _sending = true);
    final repo = ref.read(examsRepositoryProvider);
    try {
      for (final entry in _attached.entries) {
        await repo.sendResultFile(
          examRequestId: entry.key,
          filePath: entry.value.path!,
          fileName: entry.value.name,
        );
      }
      ref.invalidate(myExamsProvider(widget.appointmentId));
      if (!mounted) return;
      _attached.clear();
      AppSnackbar.success(context, 'Resultado(s) enviado(s) com segurança.');
      Navigator.of(context).maybePop();
    } on ApiException catch (e) {
      if (mounted) AppSnackbar.error(context, e.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final exams = ref.watch(myExamsProvider(widget.appointmentId));

    return Scaffold(
      body: SafeArea(
        child: AsyncView<List<ExamRequest>>(
          value: exams,
          onRetry: () => ref.invalidate(myExamsProvider(widget.appointmentId)),
          data: (list) => _content(context, list),
        ),
      ),
      bottomNavigationBar: switch (exams) {
        AsyncData(:final value) when value.any((e) => e.isPending) =>
          _SendBar(sending: _sending, onSend: _sendAll),
        _ => null,
      },
    );
  }

  Widget _content(BuildContext context, List<ExamRequest> list) {
    if (list.isEmpty) {
      return ListView(
        children: const [
          _Header(subtitle: 'Solicitados pelo médico'),
          SizedBox(height: 60),
          EmptyState(
            icon: Icons.science_outlined,
            title: 'Nenhum exame solicitado',
            message:
                'Quando o médico pedir um exame, ele aparece aqui para envio.',
          ),
        ],
      );
    }

    final returnDate = list
        .map((e) => e.appointmentAt)
        .whereType<DateTime>()
        .fold<DateTime?>(null, (a, b) => a == null || b.isBefore(a) ? b : a);
    final pending = list.where((e) => e.isPending).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        _Header(
          subtitle: returnDate != null
              ? 'Para o retorno · ${BrDate.dayMonth(returnDate)}'
              : 'Solicitados pelo médico',
        ),
        if (returnDate != null) ...[
          InfoBanner(
            label: 'Entregar até',
            value: 'Retorno · ${BrDate.dayMonthTime(returnDate)}',
            tone: PillToneLike.info,
          ),
          AppGap.vLg,
        ],
        for (final e in list) ...[
          _ExamCard(exam: e),
          AppGap.vMd,
        ],
        for (final e in pending) ...[
          _AttachCard(
            exam: e,
            file: _attached[e.id],
            onTap: () => _pick(e),
          ),
          AppGap.vMd,
        ],
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.subtitle});
  final String subtitle;
  @override
  Widget build(BuildContext context) => AppScreenHeader(
        title: 'Exames solicitados',
        subtitle: subtitle,
        showAvatar: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      );
}

class _ExamCard extends StatelessWidget {
  const _ExamCard({required this.exam});
  final ExamRequest exam;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final (tone, label) = switch (exam.status) {
      ExamStatus.enviado => (PillTone.ok, 'Enviado'),
      ExamStatus.avaliado => (PillTone.brand, 'Avaliado'),
      ExamStatus.cancelado => (PillTone.crit, 'Cancelado'),
      ExamStatus.pendente => (PillTone.warn, 'Pendente'),
    };

    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.12),
              borderRadius: AppRadius.innerR,
            ),
            child: Icon(Icons.description_outlined, color: scheme.primary),
          ),
          AppGap.hMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(exam.name,
                    style: text.titleMedium
                        ?.copyWith(fontSize: 17, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('Solicitado · ${BrDate.dayMonth(exam.createdAt)}',
                    style: text.bodySmall),
              ],
            ),
          ),
          AppGap.hSm,
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: StatusPill(label, tone: tone, dense: true),
          ),
        ],
      ),
    );
  }
}

/// Card tracejado de anexar (design `enviar_exames.png`).
class _AttachCard extends StatelessWidget {
  const _AttachCard({required this.exam, required this.onTap, this.file});
  final ExamRequest exam;
  final VoidCallback onTap;
  final PlatformFile? file;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final hasFile = file != null;
    return InkWell(
      borderRadius: AppRadius.cardR,
      onTap: onTap,
      child: CustomPaint(
        painter: _DashedBorderPainter(
          color: scheme.primary.withValues(alpha: 0.55),
          radius: AppRadius.card,
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(hasFile ? Icons.check_circle : Icons.add,
                      color: scheme.primary, size: 20),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      hasFile
                          ? file!.name
                          : 'Anexar ${exam.name.toLowerCase()}',
                      style: text.titleMedium?.copyWith(
                          color: scheme.primary, fontWeight: FontWeight.w700),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                hasFile
                    ? 'Toque para trocar o arquivo'
                    : 'Foto, PDF ou arquivo · envio seguro (TLS)',
                style: text.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pinta uma borda tracejada arredondada.
class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.color, required this.radius});
  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    const dash = 6.0;
    const gap = 4.0;
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(
          metric.extractPath(d, d + dash),
          paint,
        );
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) =>
      old.color != color || old.radius != radius;
}

class _SendBar extends StatelessWidget {
  const _SendBar({required this.sending, required this.onSend});
  final bool sending;
  final VoidCallback onSend;
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: AppButton(
          label: 'Enviar ao médico',
          icon: Icons.send_outlined,
          loading: sending,
          onPressed: onSend,
        ),
      ),
    );
  }
}

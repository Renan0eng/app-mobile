import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/utils/date_format.dart';
import '../../../shared/shared.dart';
import '../../attendances/data/attendances_repository.dart';
import '../../attendances/domain/attendance.dart';
import '../../auth/presentation/auth_controller.dart';

/// Lista de "Meus atendimentos" do médico, com paginação por scroll infinito.
/// Toca no cartão → abre o detalhe (`/doctor/attendances/:id`).
class DoctorAttendancesScreen extends ConsumerStatefulWidget {
  const DoctorAttendancesScreen({super.key});

  @override
  ConsumerState<DoctorAttendancesScreen> createState() =>
      _DoctorAttendancesScreenState();
}

class _DoctorAttendancesScreenState
    extends ConsumerState<DoctorAttendancesScreen> {
  static const _pageSize = 15;

  final _scroll = ScrollController();
  final List<Attendance> _items = [];
  int _page = 1;
  bool _loading = false;
  bool _loadingMore = false;
  bool _hasMore = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadFirst());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll.position.pixels >=
        _scroll.position.maxScrollExtent - 300) {
      _loadMore();
    }
  }

  String? get _doctorId => ref.read(currentUserProvider)?.id;

  Future<void> _loadFirst() async {
    final id = _doctorId;
    if (id == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await ref
          .read(attendancesRepositoryProvider)
          .listByProfessional(professionalId: id, page: 1, pageSize: _pageSize);
      if (!mounted) return;
      setState(() {
        _items
          ..clear()
          ..addAll(page);
        _page = 1;
        _hasMore = page.length == _pageSize;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || _loading || !_hasMore) return;
    final id = _doctorId;
    if (id == null) return;
    setState(() => _loadingMore = true);
    try {
      final next = _page + 1;
      final page = await ref
          .read(attendancesRepositoryProvider)
          .listByProfessional(
              professionalId: id, page: next, pageSize: _pageSize);
      if (!mounted) return;
      setState(() {
        _items.addAll(page);
        _page = next;
        _hasMore = page.length == _pageSize;
        _loadingMore = false;
      });
    } on ApiException {
      if (!mounted) return;
      setState(() => _loadingMore = false);
    }
  }

  Future<void> _refresh() => _loadFirst();

  @override
  Widget build(BuildContext context) {
    if (_loading && _items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null && _items.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 80),
            EmptyState(
              icon: Icons.error_outline,
              title: 'Não foi possível carregar',
              message: 'Verifique sua conexão e tente novamente.',
              actionLabel: 'Tentar novamente',
              onAction: _loadFirst,
            ),
          ],
        ),
      );
    }

    if (_items.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 80),
            EmptyState(
              icon: Icons.medical_information_outlined,
              title: 'Nenhum atendimento',
              message: 'Seus atendimentos aparecem aqui.',
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.separated(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        itemCount: _items.length + 1,
        separatorBuilder: (_, i) => AppGap.vMd,
        itemBuilder: (_, i) {
          if (i == _items.length) {
            if (_loadingMore) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            return const SizedBox.shrink();
          }
          final a = _items[i];
          return _DoctorAttendanceCard(
            attendance: a,
            onTap: () => context.push('/doctor/attendances/${a.id}'),
          );
        },
      ),
    );
  }
}

class _DoctorAttendanceCard extends StatelessWidget {
  const _DoctorAttendanceCard({required this.attendance, required this.onTap});
  final Attendance attendance;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final a = attendance;
    final (tone, label) = switch (a.status) {
      AttendanceStatus.concluido => (PillTone.brand, 'Concluído'),
      AttendanceStatus.cancelado => (PillTone.crit, 'Cancelado'),
      AttendanceStatus.emAndamento => (PillTone.warn, 'Em andamento'),
    };
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  a.patientName ?? 'Paciente',
                  style: text.titleSmall,
                ),
              ),
              StatusPill(label, tone: tone, dense: true),
            ],
          ),
          const SizedBox(height: 4),
          Text(BrDate.dayMonth(a.attendanceDate), style: text.bodySmall),
          AppGap.vSm,
          Row(
            children: [
              if (a.prescriptions.isNotEmpty) ...[
                Icon(Icons.medication_outlined,
                    size: 16,
                    color: scheme.onSurface.withValues(alpha: 0.6)),
                const SizedBox(width: 6),
                Text('${a.prescriptions.length} medicamento(s)',
                    style: text.bodySmall),
              ],
              if (a.prescriptions.isNotEmpty && a.examRequests.isNotEmpty)
                const SizedBox(width: 14),
              if (a.examRequests.isNotEmpty) ...[
                Icon(Icons.science_outlined,
                    size: 16,
                    color: scheme.onSurface.withValues(alpha: 0.6)),
                const SizedBox(width: 6),
                Text('${a.examRequests.length} exame(s)',
                    style: text.bodySmall),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

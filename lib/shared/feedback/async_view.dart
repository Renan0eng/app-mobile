import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_exception.dart';
import 'empty_state.dart';

/// Renderiza um [AsyncValue] com estados padrão de carregando/erro.
///
/// O estado vazio fica a cargo do [data] builder (que sabe se a lista está
/// vazia). O erro usa [EmptyState] com botão de "Tentar de novo" quando
/// [onRetry] é informado.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({
    super.key,
    required this.value,
    required this.data,
    this.onRetry,
    this.loading,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback? onRetry;
  final Widget? loading;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: data,
      loading: () =>
          loading ?? const Center(child: CircularProgressIndicator()),
      error: (e, _) => EmptyState(
        icon: Icons.cloud_off_outlined,
        title: 'Não foi possível carregar',
        message: e is ApiException ? e.message : 'Tente novamente.',
        actionLabel: onRetry != null ? 'Tentar de novo' : null,
        onAction: onRetry,
      ),
    );
  }
}

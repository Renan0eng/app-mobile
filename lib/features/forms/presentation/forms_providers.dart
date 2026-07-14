import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/forms_repository.dart';
import '../domain/pain_form.dart';

/// Estrutura completa de um formulário (perguntas) por id.
final formDetailProvider =
    FutureProvider.autoDispose.family<PainForm, String>(
  (ref, id) => ref.watch(formsRepositoryProvider).getForm(id),
);

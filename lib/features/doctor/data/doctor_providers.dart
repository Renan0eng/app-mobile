import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'local_notes_store.dart';

/// Banco local CIFRADO das notas privadas do médico (device-only, SQLCipher).
/// Instância única por app — a chave fica no Keystore/Keychain.
final localNotesStoreProvider =
    Provider<LocalNotesStore>((ref) => LocalNotesStore());

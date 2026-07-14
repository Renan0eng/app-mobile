import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'network/dio_client.dart';
import 'push/push_service.dart';
import 'storage/token_store.dart';

/// Serviços de infraestrutura compartilhados por todo o app.
final tokenStoreProvider = Provider<TokenStore>((ref) => TokenStore());

final dioClientProvider = Provider<DioClient>(
  (ref) => DioClient(ref.watch(tokenStoreProvider)),
);

final dioProvider = Provider<Dio>((ref) => ref.watch(dioClientProvider).dio);

final pushServiceProvider =
    Provider<PushService>((ref) => PushService(ref.watch(dioProvider)));

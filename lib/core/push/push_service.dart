import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Handler de mensagens em SEGUNDO PLANO / app fechado.
///
/// Precisa ser função top-level e anotada com vm:entry-point para o Flutter
/// conseguir invocá-la num isolate separado quando o app não está rodando.
@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  // O sistema já exibe a notificação da bandeja automaticamente quando o
  // payload tem bloco `notification`. Aqui poderíamos agendar lembretes
  // locais ou marcar dados a sincronizar ao abrir. Mantemos sem conteúdo
  // clínico: o payload traz apenas ids/rótulos.
  debugPrint('[push:bg] ${message.messageId} data=${message.data}');
}

/// Integra Firebase Cloud Messaging com o backend (`POST /push/subscribe`)
/// e com as notificações locais (exibição em primeiro plano).
class PushService {
  PushService(this._dio);

  final Dio _dio;
  final _local = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _androidChannel = AndroidNotificationChannel(
    'pvai_default',
    'Avisos do PVAI Sem Dor',
    description: 'Lembretes de dose, exames e atendimentos.',
    importance: Importance.high,
  );

  /// Pede permissão, prepara canais e registra o dispositivo no backend.
  /// Chamar após o login (quando já há Bearer token para o /push/subscribe).
  Future<void> registerForUser() async {
    try {
      await _ensureLocalSetup();

      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(alert: true, badge: true, sound: true);

      // Exibe notificação local quando a mensagem chega com o app aberto.
      FirebaseMessaging.onMessage.listen(_showForeground);

      final token = await messaging.getToken();
      if (token != null) await _subscribeBackend(token);

      messaging.onTokenRefresh.listen(_subscribeBackend);
    } catch (e) {
      debugPrint('[push] indisponível (Firebase não configurado?): $e');
    }
  }

  Future<void> _ensureLocalSetup() async {
    if (_ready) return;
    const initAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initIOS = DarwinInitializationSettings();
    await _local.initialize(
      const InitializationSettings(android: initAndroid, iOS: initIOS),
    );
    await _local
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_androidChannel);
    _ready = true;
  }

  void _showForeground(RemoteMessage message) {
    final n = message.notification;
    if (n == null) return;
    _local.show(
      n.hashCode,
      n.title,
      n.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _androidChannel.id,
          _androidChannel.name,
          channelDescription: _androidChannel.description,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
    );
  }

  Future<void> _subscribeBackend(String deviceToken) async {
    try {
      await _dio.post('/push/subscribe', data: {
        'deviceToken': deviceToken,
        'userAgent': defaultTargetPlatform.name,
      });
    } on DioException catch (e) {
      debugPrint('[push] falha ao registrar no backend: ${e.message}');
    }
  }
}

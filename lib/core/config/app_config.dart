/// Configuração central do app.
///
/// A base da API aponta para o mesmo backend NestJS do site da prefeitura.
/// Pode ser sobrescrita em build/CI com:
///   flutter run --dart-define=API_BASE_URL=https://...
class AppConfig {
  const AppConfig._();

  /// Base da API (mesma do painel web — src/services/api.ts).
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:4000',
  );

  /// Nome exibido do produto.
  static const String appName = 'PVAI Sem Dor';

  /// Tópico FCM padrão para avisos gerais da unidade.
  static const String defaultPushTopic = 'pvai-geral';
}

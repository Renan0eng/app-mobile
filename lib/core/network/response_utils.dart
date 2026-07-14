/// Normaliza a resposta de uma rota de listagem em `List<Map>`.
///
/// O backend às vezes devolve uma lista pura e às vezes um envelope paginado
/// (`{ data: [...] }`, `{ items: [...] }`, `{ results: [...] }`). Este helper
/// aceita ambos para os repositórios não precisarem saber a forma exata.
List<Map<String, dynamic>> asJsonList(dynamic data) {
  final list = switch (data) {
    List l => l,
    Map m when m['data'] is List => m['data'] as List,
    Map m when m['items'] is List => m['items'] as List,
    Map m when m['results'] is List => m['results'] as List,
    _ => const [],
  };
  return list
      .whereType<Map>()
      .map((e) => e.cast<String, dynamic>())
      .toList(growable: false);
}

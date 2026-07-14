class Grupo {
  Grupo({required this.idGrupo, required this.nome});

  factory Grupo.fromJson(Map<String, dynamic> json) => Grupo(
        idGrupo: json['idGrupo'] as int,
        nome: json['nome'] as String,
      );

  final int idGrupo;
  final String nome;
}

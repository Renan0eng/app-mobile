/// Tipo de usuário — espelha o enum `EnumUserType` do backend.
enum UserType { admin, usuario, medico, paciente }

UserType _userTypeFrom(String? raw) {
  switch (raw?.toUpperCase()) {
    case 'ADMIN':
      return UserType.admin;
    case 'MEDICO':
      return UserType.medico;
    case 'USUARIO':
      return UserType.usuario;
    case 'PACIENTE':
    default:
      return UserType.paciente;
  }
}

/// Usuário autenticado (paciente ou médico), mapeado do model `User` do Prisma.
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.cpf,
    required this.type,
    this.active = false,
    this.avatar,
    this.phone,
    this.unidadeSaude,
    this.crm,
    this.especialidade,
    this.locaisAtendimento = const [],
  });

  final String id;
  final String name;
  final String email;
  final String cpf;
  final UserType type;
  final bool active;
  final String? avatar;
  final String? phone;
  final String? unidadeSaude;
  final String? crm;
  final String? especialidade;

  /// Locais de trabalho/atendimento do profissional (MEDICO/USUARIO).
  final List<String> locaisAtendimento;

  bool get isDoctor => type == UserType.medico;
  bool get isPatient => type == UserType.paciente;

  /// Iniciais para avatar (ex.: "Alceu Ribeiro" -> "AR").
  String get initials {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: (json['idUser'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      cpf: (json['cpf'] ?? '').toString(),
      type: _userTypeFrom(json['type'] as String?),
      active: json['active'] == true,
      avatar: json['avatar'] as String?,
      phone: json['phone'] as String?,
      unidadeSaude: json['unidadeSaude'] as String?,
      crm: json['crm'] as String?,
      especialidade: json['especialidade'] as String?,
      locaisAtendimento: (json['locaisAtendimento'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }
}

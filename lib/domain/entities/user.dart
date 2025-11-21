/// Representa um usuário do sistema (cidadão que cria denúncias ou envia feedback).
class User {
  final String id;
  final String name;
  final String? email;
  final DateTime createdAt;

  User({
    required this.id,
    required this.name,
    this.email,
    required this.createdAt,
  });
}


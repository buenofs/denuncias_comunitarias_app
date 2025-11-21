import '../entities/user.dart';

/// Representa a avaliação de um cidadão sobre a resposta à denúncia.
/// Um feedback é sempre associado a uma denúncia específica e criado por um usuário.
class Feedback {
  final String id;
  final String reportId;
  final int rating; // Avaliação de 1 a 5
  final String? comment;
  final DateTime createdAt;
  final User createdBy;

  Feedback({
    required this.id,
    required this.reportId,
    required this.rating,
    this.comment,
    required this.createdAt,
    required this.createdBy,
  });
}


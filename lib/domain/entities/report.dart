import '../enums/report_category.dart';
import '../enums/report_status.dart';
import 'user.dart';
import 'feedback.dart';

/// Entidade principal que representa uma denúncia comunitária.
/// Uma denúncia é criada por um usuário e pode receber múltiplos feedbacks.
class Report {
  final String id;
  final String title;
  final String description;
  final ReportCategory category;
  final ReportStatus status;
  final double latitude;
  final double longitude;
  final String? photoPath;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final User createdBy;
  final List<Feedback> feedbacks;

  Report({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    ReportStatus? status,
    required this.latitude,
    required this.longitude,
    this.photoPath,
    required this.createdAt,
    this.updatedAt,
    required this.createdBy,
    List<Feedback>? feedbacks,
  })  : status = status ?? ReportStatus.pending,
        feedbacks = feedbacks ?? [];
}


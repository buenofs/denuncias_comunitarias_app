import '../entities/report.dart';
import '../entities/feedback.dart';
import '../enums/report_category.dart';
import '../enums/report_status.dart';

/// Interface do repositório de denúncias.
/// 
/// Essa é a "porta de entrada" entre o domínio (lógica de negócio) e o armazenamento de dados.
/// Qualquer implementação (JSON, API, etc.) precisa seguir esse contrato.
/// 
/// A ideia é que os casos de uso chamam essa interface sem saber se tá usando JSON ou outra coisa.
abstract class ReportRepository {
  /// Cria uma nova denúncia.
  Future<Report> createReport(Report report);

  /// Busca denúncias, opcionalmente filtradas por categoria e/ou status.
  Future<List<Report>> getReports({
    ReportCategory? category,
    ReportStatus? status,
  });

  /// Busca uma denúncia específica pelo ID.
  Future<Report?> getReportById(String id);

  /// Atualiza o status de uma denúncia.
  Future<Report> updateReportStatus(String id, ReportStatus newStatus);

  /// Adiciona um feedback a uma denúncia.
  Future<void> addFeedback(String reportId, Feedback feedback);
}


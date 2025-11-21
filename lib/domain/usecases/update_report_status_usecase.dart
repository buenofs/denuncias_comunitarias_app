import '../repositories/report_repository.dart';
import '../entities/report.dart';
import '../enums/report_status.dart';

/// Caso de uso para atualizar o status de uma denúncia.
/// Usado quando o poder público ou administrador muda o status (ex: pendente -> em análise -> resolvido).
class UpdateReportStatusUseCase {
  final ReportRepository _repository;

  UpdateReportStatusUseCase(this._repository);

  /// Atualiza o status de uma denúncia.
  /// Retorna a denúncia atualizada.
  Future<Report> call({
    required String id,
    required ReportStatus newStatus,
  }) async {
    if (id.trim().isEmpty) {
      throw ArgumentError('O ID da denúncia não pode estar vazio');
    }

    // Buscar a denúncia atual para verificar se o status já é o mesmo
    final currentReport = await _repository.getReportById(id);
    if (currentReport == null) {
      throw ArgumentError('Denúncia não encontrada');
    }

    // Se o status já é o mesmo, retornar sem fazer update
    if (currentReport.status == newStatus) {
      return currentReport;
    }

    // Atualizar o status
    return await _repository.updateReportStatus(id, newStatus);
  }
}


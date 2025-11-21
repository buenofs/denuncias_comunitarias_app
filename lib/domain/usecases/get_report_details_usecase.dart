import '../repositories/report_repository.dart';
import '../entities/report.dart';

/// Caso de uso para obter os detalhes de uma denúncia específica.
/// Retorna null se a denúncia não for encontrada.
class GetReportDetailsUseCase {
  final ReportRepository _repository;

  GetReportDetailsUseCase(this._repository);

  /// Busca uma denúncia pelo seu ID.
  /// Retorna null se não encontrar ou se o ID estiver vazio.
  Future<Report?> call(String id) async {
    if (id.trim().isEmpty) {
      throw ArgumentError('O ID da denúncia não pode estar vazio');
    }

    return await _repository.getReportById(id);
  }
}


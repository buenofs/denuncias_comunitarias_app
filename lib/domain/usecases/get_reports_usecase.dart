import '../repositories/report_repository.dart';
import '../entities/report.dart';
import '../enums/report_category.dart';
import '../enums/report_status.dart';

/// Caso de uso pra buscar a lista de denúncias.
/// 
/// Bem simples: só delega pro repositório buscar as denúncias, com filtros opcionais.
/// A tela chama esse cara quando precisa mostrar a lista ou aplicar filtros.
class GetReportsUseCase {
  final ReportRepository _repository;

  GetReportsUseCase(this._repository);

  /// Busca a lista de denúncias, opcionalmente filtradas por categoria e/ou status.
  Future<List<Report>> call({
    ReportCategory? category,
    ReportStatus? status,
  }) async {
    return await _repository.getReports(
      category: category,
      status: status,
    );
  }
}


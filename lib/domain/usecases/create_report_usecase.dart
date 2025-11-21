import '../repositories/report_repository.dart';
import '../entities/report.dart';
import '../entities/user.dart';
import '../enums/report_category.dart';
import '../enums/report_status.dart';

/// Caso de uso responsável por criar uma nova denúncia urbana.
/// 
/// Esse é o "orquestrador": valida os dados que vêm da tela, cria o objeto Report
/// com status pending (regra de negócio), e manda pro repositório salvar.
/// A tela não precisa saber como validar ou criar o Report, só chama esse cara aqui.
class CreateReportUseCase {
  final ReportRepository _repository;

  CreateReportUseCase(this._repository);

  /// Cria uma nova denúncia com os dados fornecidos.
  /// Valida os dados antes de criar e salvar.
  Future<Report> call({
    required String title,
    required String description,
    required ReportCategory category,
    required double latitude,
    required double longitude,
    String? photoPath,
    required User createdBy,
  }) async {
    // Validações básicas
    if (title.trim().isEmpty) {
      throw ArgumentError('O título não pode estar vazio');
    }

    if (description.trim().isEmpty) {
      throw ArgumentError('A descrição não pode estar vazia');
    }

    // Validação simples de coordenadas (latitude entre -90 e 90, longitude entre -180 e 180)
    if (latitude < -90 || latitude > 90) {
      throw ArgumentError('Latitude inválida');
    }

    if (longitude < -180 || longitude > 180) {
      throw ArgumentError('Longitude inválida');
    }

    // Gerar ID simples usando timestamp
    final id = DateTime.now().millisecondsSinceEpoch.toString();

    // Criar objeto Report
    final report = Report(
      id: id,
      title: title.trim(),
      description: description.trim(),
      category: category,
      status: ReportStatus.pending,
      latitude: latitude,
      longitude: longitude,
      photoPath: photoPath,
      createdAt: DateTime.now(),
      createdBy: createdBy,
      feedbacks: [],
    );

    // Salvar no repositório
    return await _repository.createReport(report);
  }
}


import '../repositories/report_repository.dart';
import '../entities/feedback.dart';
import '../entities/user.dart';

/// Caso de uso para enviar um feedback sobre uma denúncia.
/// Valida o rating e cria o objeto Feedback antes de salvar.
class SendFeedbackUseCase {
  final ReportRepository _repository;

  SendFeedbackUseCase(this._repository);

  /// Registra um feedback sobre uma denúncia.
  /// Valida o rating (deve estar entre 1 e 5) antes de criar e salvar.
  Future<void> call({
    required String reportId,
    required int rating,
    String? comment,
    required User createdBy,
  }) async {
    // Validações básicas
    if (reportId.trim().isEmpty) {
      throw ArgumentError('O ID da denúncia não pode estar vazio');
    }

    if (rating < 1 || rating > 5) {
      throw ArgumentError('A avaliação deve estar entre 1 e 5');
    }

    // Verificar se a denúncia existe
    final report = await _repository.getReportById(reportId);
    if (report == null) {
      throw ArgumentError('Denúncia não encontrada');
    }

    // Gerar ID simples usando timestamp
    final id = DateTime.now().millisecondsSinceEpoch.toString();

    // Criar objeto Feedback
    final feedback = Feedback(
      id: id,
      reportId: reportId,
      rating: rating,
      comment: comment?.trim(),
      createdAt: DateTime.now(),
      createdBy: createdBy,
    );

    // Salvar no repositório
    await _repository.addFeedback(reportId, feedback);
  }
}


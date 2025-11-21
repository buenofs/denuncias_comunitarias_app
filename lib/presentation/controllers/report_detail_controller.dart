import 'package:flutter/foundation.dart';
import '../../domain/usecases/get_report_details_usecase.dart';
import '../../domain/usecases/update_report_status_usecase.dart';
import '../../domain/usecases/send_feedback_usecase.dart';
import '../../domain/entities/report.dart';
import '../../domain/entities/user.dart';
import '../../domain/enums/report_status.dart';
import '../../domain/services/notification_service.dart';

/// Controller para gerenciar os detalhes de uma denúncia.
/// 
/// A UI deve:
/// - Chamar loadReport(id) ao abrir a tela de detalhes
/// - Usar report para exibir dados (título, descrição, status, feedbacks etc.)
/// - Chamar updateStatus ao clicar em botões de alteração de status
/// - Chamar sendFeedback ao enviar o formulário de feedback
class ReportDetailController extends ChangeNotifier {
  final GetReportDetailsUseCase _getReportDetailsUseCase;
  final UpdateReportStatusUseCase _updateReportStatusUseCase;
  final SendFeedbackUseCase _sendFeedbackUseCase;
  final NotificationService? _notificationService;

  ReportDetailController(
    this._getReportDetailsUseCase,
    this._updateReportStatusUseCase,
    this._sendFeedbackUseCase, [
    this._notificationService,
  ]);

  Report? _report;
  bool _isLoading = false;
  bool _isUpdatingStatus = false;
  bool _isSendingFeedback = false;
  String? _errorMessage;

  Report? get report => _report;
  bool get isLoading => _isLoading;
  bool get isUpdatingStatus => _isUpdatingStatus;
  bool get isSendingFeedback => _isSendingFeedback;
  String? get errorMessage => _errorMessage;

  /// Carrega os detalhes de uma denúncia pelo ID.
  Future<void> loadReport(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _report = await _getReportDetailsUseCase.call(id);
      if (_report == null) {
        _errorMessage = 'Denúncia não encontrada';
      }
    } catch (e) {
      _errorMessage = 'Erro ao carregar denúncia: ${e.toString()}';
      _report = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Atualiza o status da denúncia.
  Future<void> updateStatus(ReportStatus newStatus) async {
    if (_report == null) return;

    _isUpdatingStatus = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _report = await _updateReportStatusUseCase.call(
        id: _report!.id,
        newStatus: newStatus,
      );
      _errorMessage = null;

      // Enviar notificação sobre mudança de status (se o serviço estiver disponível)
      final notificationService = _notificationService;
      if (notificationService != null) {
        final statusLabel = newStatus.label;
        await notificationService.sendNotification(
          title: 'Status da denúncia atualizado',
          body: 'Sua denúncia "${_report!.title}" foi marcada como: $statusLabel',
        );
      }
    } catch (e) {
      _errorMessage = 'Erro ao atualizar status: ${e.toString()}';
    } finally {
      _isUpdatingStatus = false;
      notifyListeners();
    }
  }

  /// Envia um feedback sobre a denúncia.
  Future<void> sendFeedback({
    required int rating,
    String? comment,
    required User currentUser,
  }) async {
    if (_report == null) return;

    _isSendingFeedback = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _sendFeedbackUseCase.call(
        reportId: _report!.id,
        rating: rating,
        comment: comment,
        createdBy: currentUser,
      );

      // Recarregar a denúncia para atualizar a lista de feedbacks
      await loadReport(_report!.id);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Erro ao enviar feedback: ${e.toString()}';
    } finally {
      _isSendingFeedback = false;
      notifyListeners();
    }
  }
}


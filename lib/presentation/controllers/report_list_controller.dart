import 'package:flutter/foundation.dart';
import '../../domain/usecases/get_reports_usecase.dart';
import '../../domain/entities/report.dart';
import '../../domain/enums/report_category.dart';
import '../../domain/enums/report_status.dart';

/// Controller pra gerenciar a lista de denúncias.
/// 
/// Conecta a lógica (use cases) com a interface (telas).
/// A tela observa os estados (isLoading, reports, etc.) e chama os métodos quando precisa.
/// Ele usa o GetReportsUseCase internamente pra buscar as denúncias do repositório.
class ReportListController extends ChangeNotifier {
  final GetReportsUseCase _getReportsUseCase;

  ReportListController(this._getReportsUseCase);

  List<Report> _reports = [];
  bool _isLoading = false;
  String? _errorMessage;
  ReportCategory? _selectedCategory;
  ReportStatus? _selectedStatus;

  List<Report> get reports => _reports;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  ReportCategory? get selectedCategory => _selectedCategory;
  ReportStatus? get selectedStatus => _selectedStatus;

  /// Carrega a lista de denúncias do repositório.
  /// Aplica os filtros de categoria e status se estiverem definidos.
  Future<void> loadReports() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _reports = await _getReportsUseCase.call(
        category: _selectedCategory,
        status: _selectedStatus,
      );
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Erro ao carregar denúncias: ${e.toString()}';
      _reports = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Define o filtro de categoria e recarrega a lista.
  void setCategoryFilter(ReportCategory? category) {
    _selectedCategory = category;
    loadReports();
  }

  /// Define o filtro de status e recarrega a lista.
  void setStatusFilter(ReportStatus? status) {
    _selectedStatus = status;
    loadReports();
  }

  /// Remove todos os filtros e recarrega a lista.
  void clearFilters() {
    _selectedCategory = null;
    _selectedStatus = null;
    loadReports();
  }
}


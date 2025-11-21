import 'package:flutter/foundation.dart';
import '../../domain/usecases/create_report_usecase.dart';
import '../../domain/entities/user.dart';
import '../../domain/enums/report_category.dart';
import '../../domain/services/location_service.dart';
import '../../domain/services/notification_service.dart';

/// Controller pro formulário de nova denúncia.
/// 
/// Guarda o estado do formulário (título, descrição, categoria, etc.) e quando o usuário
/// clica em "Enviar", chama o CreateReportUseCase pra criar a denúncia.
/// Também pode usar o LocationService pra preencher a localização automaticamente.
class ReportFormController extends ChangeNotifier {
  final CreateReportUseCase _createReportUseCase;
  final LocationService? _locationService;
  final NotificationService? _notificationService;

  ReportFormController(
    this._createReportUseCase, [
    this._locationService,
    this._notificationService,
  ]);

  String _title = '';
  String _description = '';
  ReportCategory? _selectedCategory;
  double? _latitude;
  double? _longitude;
  String? _photoPath;
  bool _isSubmitting = false;
  String? _errorMessage;

  String get title => _title;
  String get description => _description;
  ReportCategory? get selectedCategory => _selectedCategory;
  double? get latitude => _latitude;
  double? get longitude => _longitude;
  String? get photoPath => _photoPath;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  void updateTitle(String value) {
    _title = value;
    notifyListeners();
  }

  void updateDescription(String value) {
    _description = value;
    notifyListeners();
  }

  void updateCategory(ReportCategory? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void updateLocation(double lat, double lng) {
    _latitude = lat;
    _longitude = lng;
    notifyListeners();
  }

  void updatePhotoPath(String? path) {
    _photoPath = path;
    notifyListeners();
  }

  /// Preenche automaticamente a localização usando o LocationService.
  /// 
  /// Este método pode ser chamado por um botão "Usar minha localização atual" na UI.
  /// Se o LocationService não estiver disponível, não faz nada.
  Future<void> fillWithCurrentLocation() async {
    final locationService = _locationService;
    if (locationService == null) {
      _errorMessage = 'Serviço de localização não disponível';
      notifyListeners();
      return;
    }

    try {
      final location = await locationService.getCurrentLocation();
      _latitude = location.latitude;
      _longitude = location.longitude;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Erro ao obter localização: ${e.toString()}';
      notifyListeners();
    }
  }

  /// Submete o formulário e cria a denúncia.
  /// Retorna true se o envio foi bem-sucedido, false caso contrário.
  Future<bool> submit(User currentUser) async {
    if (_title.trim().isEmpty || _description.trim().isEmpty) {
      _errorMessage = 'Preencha título e descrição';
      notifyListeners();
      return false;
    }

    if (_selectedCategory == null) {
      _errorMessage = 'Selecione uma categoria';
      notifyListeners();
      return false;
    }

    if (_latitude == null || _longitude == null) {
      _errorMessage = 'Defina a localização';
      notifyListeners();
      return false;
    }

    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _createReportUseCase.call(
        title: _title,
        description: _description,
        category: _selectedCategory!,
        latitude: _latitude!,
        longitude: _longitude!,
        photoPath: _photoPath,
        createdBy: currentUser,
      );

      // Enviar notificação de sucesso (se o serviço estiver disponível)
      final notificationService = _notificationService;
      if (notificationService != null) {
        await notificationService.sendNotification(
          title: 'Denúncia registrada',
          body: 'Sua denúncia "${_title}" foi registrada com sucesso!',
        );
      }

      _isSubmitting = false;
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _isSubmitting = false;
      _errorMessage = 'Erro ao criar denúncia: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Limpa o formulário.
  void reset() {
    _title = '';
    _description = '';
    _selectedCategory = null;
    _latitude = null;
    _longitude = null;
    _photoPath = null;
    _errorMessage = null;
    notifyListeners();
  }
}


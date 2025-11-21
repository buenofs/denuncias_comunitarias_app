import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/repositories/report_repository.dart';
import '../../domain/entities/report.dart';
import '../../domain/entities/feedback.dart';
import '../../domain/entities/user.dart';
import '../../domain/enums/report_category.dart';
import '../../domain/enums/report_status.dart';

/// Repositório simples usando JSON armazenado no shared_preferences.
/// 
/// Salva tudo em um JSON e funciona em web, mobile e desktop.
/// Os dados ficam persistidos localmente no dispositivo/navegador.
class JsonReportRepository implements ReportRepository {
  static const String _reportsKey = 'denuncias_reports';
  static const String _feedbacksKey = 'denuncias_feedbacks';

  /// Carrega todos os reports do JSON
  Future<List<Report>> _loadReports() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_reportsKey);
    
    if (jsonString == null || jsonString.isEmpty) {
      // Se não tem dados, cria dados de exemplo e salva
      final seedReports = _getSeedReports();
      await _saveReports(seedReports);
      return seedReports;
    }
    
    final List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList.map((json) => _reportFromJson(json)).toList();
  }

  /// Salva todos os reports no JSON
  Future<void> _saveReports(List<Report> reports) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = reports.map((r) => _reportToJson(r)).toList();
    await prefs.setString(_reportsKey, jsonEncode(jsonList));
  }

  /// Carrega todos os feedbacks do JSON
  Future<List<Feedback>> _loadFeedbacks() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_feedbacksKey);
    
    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }
    
    final List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList.map((json) => _feedbackFromJson(json)).toList();
  }

  /// Salva todos os feedbacks no JSON
  Future<void> _saveFeedbacks(List<Feedback> feedbacks) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = feedbacks.map((f) => _feedbackToJson(f)).toList();
    await prefs.setString(_feedbacksKey, jsonEncode(jsonList));
  }

  @override
  Future<Report> createReport(Report report) async {
    final reports = await _loadReports();
    reports.add(report);
    await _saveReports(reports);
    return report;
  }

  @override
  Future<List<Report>> getReports({
    ReportCategory? category,
    ReportStatus? status,
  }) async {
    var reports = await _loadReports();
    final feedbacks = await _loadFeedbacks();
    
    // Adicionar feedbacks aos reports (criar novos objetos porque feedbacks é final)
    reports = reports.map((report) {
      final reportFeedbacks = feedbacks.where((f) => f.reportId == report.id).toList();
      return Report(
        id: report.id,
        title: report.title,
        description: report.description,
        category: report.category,
        status: report.status,
        latitude: report.latitude,
        longitude: report.longitude,
        photoPath: report.photoPath,
        createdAt: report.createdAt,
        updatedAt: report.updatedAt,
        createdBy: report.createdBy,
        feedbacks: reportFeedbacks,
      );
    }).toList();
    
    // Aplicar filtros
    if (category != null) {
      reports = reports.where((r) => r.category == category).toList();
    }
    if (status != null) {
      reports = reports.where((r) => r.status == status).toList();
    }
    
    // Ordenar por data (mais recente primeiro)
    reports.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    
    return reports;
  }

  @override
  Future<Report?> getReportById(String id) async {
    final reports = await _loadReports();
    final feedbacks = await _loadFeedbacks();
    
    try {
      final report = reports.firstWhere((r) => r.id == id);
      
      // Adicionar feedbacks (criar novo objeto porque feedbacks é final)
      final reportFeedbacks = feedbacks.where((f) => f.reportId == id).toList();
      return Report(
        id: report.id,
        title: report.title,
        description: report.description,
        category: report.category,
        status: report.status,
        latitude: report.latitude,
        longitude: report.longitude,
        photoPath: report.photoPath,
        createdAt: report.createdAt,
        updatedAt: report.updatedAt,
        createdBy: report.createdBy,
        feedbacks: reportFeedbacks,
      );
    } catch (e) {
      return null;
    }
  }

  @override
  Future<Report> updateReportStatus(String id, ReportStatus newStatus) async {
    final reports = await _loadReports();
    final index = reports.indexWhere((r) => r.id == id);
    
    if (index == -1) {
      throw Exception('Denúncia não encontrada');
    }
    
    // Criar novo objeto porque status e updatedAt são final
    final oldReport = reports[index];
    final updatedReport = Report(
      id: oldReport.id,
      title: oldReport.title,
      description: oldReport.description,
      category: oldReport.category,
      status: newStatus,
      latitude: oldReport.latitude,
      longitude: oldReport.longitude,
      photoPath: oldReport.photoPath,
      createdAt: oldReport.createdAt,
      updatedAt: DateTime.now(),
      createdBy: oldReport.createdBy,
      feedbacks: oldReport.feedbacks,
    );
    
    reports[index] = updatedReport;
    await _saveReports(reports);
    return updatedReport;
  }

  @override
  Future<void> addFeedback(String reportId, Feedback feedback) async {
    final feedbacks = await _loadFeedbacks();
    feedbacks.add(feedback);
    await _saveFeedbacks(feedbacks);
  }

  /// Converte Report para JSON
  Map<String, dynamic> _reportToJson(Report report) {
    return {
      'id': report.id,
      'title': report.title,
      'description': report.description,
      'category': report.category.name,
      'status': report.status.name,
      'latitude': report.latitude,
      'longitude': report.longitude,
      'photoPath': report.photoPath,
      'createdAt': report.createdAt.toIso8601String(),
      'updatedAt': report.updatedAt?.toIso8601String(),
      'createdBy': {
        'id': report.createdBy.id,
        'name': report.createdBy.name,
        'email': report.createdBy.email,
        'createdAt': report.createdBy.createdAt.toIso8601String(),
      },
    };
  }

  /// Converte JSON para Report
  Report _reportFromJson(Map<String, dynamic> json) {
    return Report(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      category: ReportCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => ReportCategory.outros,
      ),
      status: ReportStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => ReportStatus.pending,
      ),
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      photoPath: json['photoPath'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      createdBy: User(
        id: json['createdBy']['id'],
        name: json['createdBy']['name'],
        email: json['createdBy']['email'],
        createdAt: DateTime.parse(json['createdBy']['createdAt']),
      ),
      feedbacks: [], // Feedbacks são carregados separadamente
    );
  }

  /// Converte Feedback para JSON
  Map<String, dynamic> _feedbackToJson(Feedback feedback) {
    return {
      'id': feedback.id,
      'reportId': feedback.reportId,
      'rating': feedback.rating,
      'comment': feedback.comment,
      'createdAt': feedback.createdAt.toIso8601String(),
      'createdBy': {
        'id': feedback.createdBy.id,
        'name': feedback.createdBy.name,
        'email': feedback.createdBy.email,
        'createdAt': feedback.createdBy.createdAt.toIso8601String(),
      },
    };
  }

  /// Converte JSON para Feedback
  Feedback _feedbackFromJson(Map<String, dynamic> json) {
    return Feedback(
      id: json['id'],
      reportId: json['reportId'],
      rating: json['rating'],
      comment: json['comment'],
      createdAt: DateTime.parse(json['createdAt']),
      createdBy: User(
        id: json['createdBy']['id'],
        name: json['createdBy']['name'],
        email: json['createdBy']['email'],
        createdAt: DateTime.parse(json['createdBy']['createdAt']),
      ),
    );
  }

  /// Retorna dados de exemplo se não houver dados salvos
  List<Report> _getSeedReports() {
    final now = DateTime.now();
    final user = User(
      id: 'user_demo_1',
      name: 'Usuário Demo',
      email: 'demo@exemplo.com',
      createdAt: now,
    );

    return [
      Report(
        id: 'report_1',
        title: 'Buraco em rua principal',
        description: 'Grande buraco na Avenida Central, próximo ao semáforo',
        category: ReportCategory.buracoNaVia,
        status: ReportStatus.pending,
        latitude: -23.5505,
        longitude: -46.6333,
        createdAt: now,
        createdBy: user,
      ),
      Report(
        id: 'report_2',
        title: 'Poste de iluminação apagado',
        description: 'Poste na Rua das Flores está sem funcionar há 3 dias',
        category: ReportCategory.iluminacaoPublica,
        status: ReportStatus.underReview,
        latitude: -23.5515,
        longitude: -46.6343,
        createdAt: now,
        createdBy: user,
      ),
      Report(
        id: 'report_3',
        title: 'Lixo acumulado em praça',
        description: 'Muito lixo acumulado na Praça Central',
        category: ReportCategory.lixoOuEntulho,
        status: ReportStatus.pending,
        latitude: -23.5525,
        longitude: -46.6353,
        createdAt: now,
        createdBy: user,
      ),
    ];
  }
}

  
import 'package:flutter_test/flutter_test.dart';
import 'package:denuncias_comunitarias_app/domain/usecases/create_report_usecase.dart';
import 'package:denuncias_comunitarias_app/domain/repositories/report_repository.dart';
import 'package:denuncias_comunitarias_app/domain/entities/report.dart';
import 'package:denuncias_comunitarias_app/domain/entities/user.dart';
import 'package:denuncias_comunitarias_app/domain/entities/feedback.dart';
import 'package:denuncias_comunitarias_app/domain/enums/report_category.dart';
import 'package:denuncias_comunitarias_app/domain/enums/report_status.dart';

/// Repositório fake simples em memória para testes.
/// Guarda os reports numa lista ao invés de usar SQLite.
class FakeReportRepository implements ReportRepository {
  final List<Report> _reports = [];

  @override
  Future<Report> createReport(Report report) async {
    _reports.add(report);
    return report;
  }

  @override
  Future<List<Report>> getReports({
    ReportCategory? category,
    ReportStatus? status,
  }) async {
    var filtered = _reports;

    if (category != null) {
      filtered = filtered.where((r) => r.category == category).toList();
    }

    if (status != null) {
      filtered = filtered.where((r) => r.status == status).toList();
    }

    return filtered;
  }

  @override
  Future<Report?> getReportById(String id) async {
    try {
      return _reports.firstWhere((r) => r.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<Report> updateReportStatus(String id, ReportStatus newStatus) async {
    final index = _reports.indexWhere((r) => r.id == id);
    if (index == -1) {
      throw Exception('Report não encontrado');
    }
    // Criar novo report com status atualizado (immutability)
    final oldReport = _reports[index];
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
    _reports[index] = updatedReport;
    return updatedReport;
  }

  @override
  Future<void> addFeedback(String reportId, Feedback feedback) async {
    // Não implementado para este teste
  }
}

void main() {
  group('CreateReportUseCase', () {
    test('deve criar um Report com status pending e dados corretos', () async {
      // Arrange: preparar repositório fake e use case
      final repository = FakeReportRepository();
      final useCase = CreateReportUseCase(repository);

      final user = User(
        id: 'user_1',
        name: 'João',
        email: 'joao@exemplo.com',
        createdAt: DateTime.now(),
      );

      // Act: chamar o caso de uso
      final report = await useCase.call(
        title: 'Buraco na rua',
        description: 'Grande buraco na Avenida Central',
        category: ReportCategory.buracoNaVia,
        latitude: -23.5505,
        longitude: -46.6333,
        createdBy: user,
      );

      // Assert: verificar se o report foi criado corretamente
      expect(report.status, ReportStatus.pending);
      expect(report.title, 'Buraco na rua');
      expect(report.description, 'Grande buraco na Avenida Central');
      expect(report.category, ReportCategory.buracoNaVia);
      expect(report.latitude, -23.5505);
      expect(report.longitude, -46.6333);
      expect(report.createdBy, user);
      expect(report.feedbacks, isEmpty);
    });

    test('deve lançar exceção quando título está vazio', () async {
      // Arrange
      final repository = FakeReportRepository();
      final useCase = CreateReportUseCase(repository);

      final user = User(
        id: 'user_1',
        name: 'João',
        createdAt: DateTime.now(),
      );

      // Act & Assert: esperar que lance ArgumentError
      expect(
        () => useCase.call(
          title: '   ', // apenas espaços
          description: 'Descrição válida',
          category: ReportCategory.buracoNaVia,
          latitude: -23.5505,
          longitude: -46.6333,
          createdBy: user,
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('deve lançar exceção quando descrição está vazia', () async {
      // Arrange
      final repository = FakeReportRepository();
      final useCase = CreateReportUseCase(repository);

      final user = User(
        id: 'user_1',
        name: 'João',
        createdAt: DateTime.now(),
      );

      // Act & Assert: esperar que lance ArgumentError
      expect(
        () => useCase.call(
          title: 'Título válido',
          description: '', // vazio
          category: ReportCategory.buracoNaVia,
          latitude: -23.5505,
          longitude: -46.6333,
          createdBy: user,
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('deve lançar exceção quando latitude é inválida', () async {
      // Arrange
      final repository = FakeReportRepository();
      final useCase = CreateReportUseCase(repository);

      final user = User(
        id: 'user_1',
        name: 'João',
        createdAt: DateTime.now(),
      );

      // Act & Assert: latitude fora do range válido
      expect(
        () => useCase.call(
          title: 'Título válido',
          description: 'Descrição válida',
          category: ReportCategory.buracoNaVia,
          latitude: 100.0, // inválido (deve ser entre -90 e 90)
          longitude: -46.6333,
          createdBy: user,
        ),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}


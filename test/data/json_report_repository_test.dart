import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:denuncias_comunitarias_app/data/repositories/json_report_repository.dart';
import 'package:denuncias_comunitarias_app/domain/entities/report.dart';
import 'package:denuncias_comunitarias_app/domain/entities/user.dart';
import 'package:denuncias_comunitarias_app/domain/entities/feedback.dart';
import 'package:denuncias_comunitarias_app/domain/enums/report_category.dart';
import 'package:denuncias_comunitarias_app/domain/enums/report_status.dart';

void main() {
  group('JsonReportRepository', () {
    late JsonReportRepository repository;

    setUp(() async {
      // Limpar SharedPreferences antes de cada teste
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      
      repository = JsonReportRepository();
    });

    test('createReport deve salvar uma denúncia e retorná-la', () async {
      // Arrange: criar um report de teste
      final user = User(
        id: 'user_test',
        name: 'Usuário Teste',
        email: 'teste@exemplo.com',
        createdAt: DateTime.now(),
      );

      final report = Report(
        id: 'report_test_1',
        title: 'Teste de denúncia',
        description: 'Descrição de teste',
        category: ReportCategory.buracoNaVia,
        status: ReportStatus.pending,
        latitude: -23.5505,
        longitude: -46.6333,
        createdAt: DateTime.now(),
        createdBy: user,
      );

      // Act: salvar no repositório
      final savedReport = await repository.createReport(report);

      // Assert: verificar se foi salvo corretamente
      expect(savedReport.id, report.id);
      expect(savedReport.title, report.title);

      // Buscar pelo ID para confirmar que está persistido
      final retrievedReport = await repository.getReportById('report_test_1');
      expect(retrievedReport, isNotNull);
      expect(retrievedReport!.title, 'Teste de denúncia');
      expect(retrievedReport.category, ReportCategory.buracoNaVia);
    });

    test('getReports deve retornar a lista de denúncias', () async {
      // Arrange: criar e salvar algumas denúncias
      final user = User(
        id: 'user_test',
        name: 'Usuário Teste',
        email: 'teste@exemplo.com',
        createdAt: DateTime.now(),
      );

      final report1 = Report(
        id: 'report_1',
        title: 'Denúncia 1',
        description: 'Descrição 1',
        category: ReportCategory.buracoNaVia,
        status: ReportStatus.pending,
        latitude: -23.5505,
        longitude: -46.6333,
        createdAt: DateTime.now(),
        createdBy: user,
      );

      final report2 = Report(
        id: 'report_2',
        title: 'Denúncia 2',
        description: 'Descrição 2',
        category: ReportCategory.iluminacaoPublica,
        status: ReportStatus.underReview,
        latitude: -23.5515,
        longitude: -46.6343,
        createdAt: DateTime.now(),
        createdBy: user,
      );

      await repository.createReport(report1);
      await repository.createReport(report2);

      // Act: buscar todas as denúncias
      final reports = await repository.getReports();

      // Assert: verificar se retornou as denúncias corretas
      expect(reports.length, greaterThanOrEqualTo(2));
      expect(reports.any((r) => r.id == 'report_1'), isTrue);
      expect(reports.any((r) => r.id == 'report_2'), isTrue);
    });

    test('getReports deve filtrar por categoria', () async {
      // Arrange: criar denúncias de categorias diferentes
      final user = User(
        id: 'user_test',
        name: 'Usuário Teste',
        email: 'teste@exemplo.com',
        createdAt: DateTime.now(),
      );

      final report1 = Report(
        id: 'report_1',
        title: 'Buraco',
        description: 'Descrição',
        category: ReportCategory.buracoNaVia,
        status: ReportStatus.pending,
        latitude: -23.5505,
        longitude: -46.6333,
        createdAt: DateTime.now(),
        createdBy: user,
      );

      final report2 = Report(
        id: 'report_2',
        title: 'Iluminação',
        description: 'Descrição',
        category: ReportCategory.iluminacaoPublica,
        status: ReportStatus.pending,
        latitude: -23.5515,
        longitude: -46.6343,
        createdAt: DateTime.now(),
        createdBy: user,
      );

      await repository.createReport(report1);
      await repository.createReport(report2);

      // Act: filtrar por categoria
      final filteredReports = await repository.getReports(
        category: ReportCategory.buracoNaVia,
      );

      // Assert: verificar se retornou apenas denúncias da categoria
      expect(filteredReports.length, greaterThanOrEqualTo(1));
      expect(
        filteredReports.every((r) => r.category == ReportCategory.buracoNaVia),
        isTrue,
      );
    });

    test('getReports deve filtrar por status', () async {
      // Arrange: criar denúncias com status diferentes
      final user = User(
        id: 'user_test',
        name: 'Usuário Teste',
        email: 'teste@exemplo.com',
        createdAt: DateTime.now(),
      );

      final report1 = Report(
        id: 'report_1',
        title: 'Pendente',
        description: 'Descrição',
        category: ReportCategory.buracoNaVia,
        status: ReportStatus.pending,
        latitude: -23.5505,
        longitude: -46.6333,
        createdAt: DateTime.now(),
        createdBy: user,
      );

      final report2 = Report(
        id: 'report_2',
        title: 'Em análise',
        description: 'Descrição',
        category: ReportCategory.iluminacaoPublica,
        status: ReportStatus.underReview,
        latitude: -23.5515,
        longitude: -46.6343,
        createdAt: DateTime.now(),
        createdBy: user,
      );

      await repository.createReport(report1);
      await repository.createReport(report2);

      // Act: filtrar por status
      final filteredReports = await repository.getReports(
        status: ReportStatus.pending,
      );

      // Assert: verificar se retornou apenas denúncias com o status
      expect(filteredReports.length, greaterThanOrEqualTo(1));
      expect(
        filteredReports.every((r) => r.status == ReportStatus.pending),
        isTrue,
      );
    });

    test('getReportById deve retornar null se não encontrar', () async {
      // Act: buscar um ID que não existe
      final report = await repository.getReportById('id_inexistente');

      // Assert: deve retornar null
      expect(report, isNull);
    });

    test('updateReportStatus deve atualizar o status corretamente', () async {
      // Arrange: criar denúncia com status pending
      final user = User(
        id: 'user_test',
        name: 'Usuário Teste',
        email: 'teste@exemplo.com',
        createdAt: DateTime.now(),
      );

      final report = Report(
        id: 'report_test',
        title: 'Teste',
        description: 'Descrição',
        category: ReportCategory.buracoNaVia,
        status: ReportStatus.pending,
        latitude: -23.5505,
        longitude: -46.6333,
        createdAt: DateTime.now(),
        createdBy: user,
      );

      await repository.createReport(report);

      // Act: atualizar status
      final updatedReport = await repository.updateReportStatus(
        'report_test',
        ReportStatus.resolved,
      );

      // Assert: verificar se o status foi atualizado
      expect(updatedReport.status, ReportStatus.resolved);
      expect(updatedReport.updatedAt, isNotNull);

      // Verificar se está persistido
      final retrievedReport = await repository.getReportById('report_test');
      expect(retrievedReport?.status, ReportStatus.resolved);
    });

    test('updateReportStatus deve lançar exceção se denúncia não existir', () async {
      // Act & Assert: tentar atualizar uma denúncia inexistente
      expect(
        () => repository.updateReportStatus(
          'id_inexistente',
          ReportStatus.resolved,
        ),
        throwsException,
      );
    });

    test('addFeedback deve adicionar feedback a uma denúncia', () async {
      // Arrange: criar denúncia e usuário
      final user = User(
        id: 'user_test',
        name: 'Usuário Teste',
        email: 'teste@exemplo.com',
        createdAt: DateTime.now(),
      );

      final report = Report(
        id: 'report_test',
        title: 'Teste',
        description: 'Descrição',
        category: ReportCategory.buracoNaVia,
        status: ReportStatus.pending,
        latitude: -23.5505,
        longitude: -46.6333,
        createdAt: DateTime.now(),
        createdBy: user,
      );

      await repository.createReport(report);

      final feedback = Feedback(
        id: 'feedback_test',
        reportId: 'report_test',
        rating: 5,
        comment: 'Excelente atendimento!',
        createdAt: DateTime.now(),
        createdBy: user,
      );

      // Act: adicionar feedback
      await repository.addFeedback('report_test', feedback);

      // Assert: verificar se o feedback foi adicionado
      final retrievedReport = await repository.getReportById('report_test');
      expect(retrievedReport?.feedbacks.length, 1);
      expect(retrievedReport?.feedbacks.first.rating, 5);
      expect(retrievedReport?.feedbacks.first.comment, 'Excelente atendimento!');
    });

    test('getReports deve incluir feedbacks nas denúncias', () async {
      // Arrange: criar denúncia e feedback
      final user = User(
        id: 'user_test',
        name: 'Usuário Teste',
        email: 'teste@exemplo.com',
        createdAt: DateTime.now(),
      );

      final report = Report(
        id: 'report_test',
        title: 'Teste',
        description: 'Descrição',
        category: ReportCategory.buracoNaVia,
        status: ReportStatus.pending,
        latitude: -23.5505,
        longitude: -46.6333,
        createdAt: DateTime.now(),
        createdBy: user,
      );

      await repository.createReport(report);

      final feedback = Feedback(
        id: 'feedback_test',
        reportId: 'report_test',
        rating: 4,
        comment: 'Bom trabalho',
        createdAt: DateTime.now(),
        createdBy: user,
      );

      await repository.addFeedback('report_test', feedback);

      // Act: buscar denúncias
      final reports = await repository.getReports();

      // Assert: verificar se o feedback está incluído
      final foundReport = reports.firstWhere((r) => r.id == 'report_test');
      expect(foundReport.feedbacks.length, 1);
      expect(foundReport.feedbacks.first.rating, 4);
    });
  });
}


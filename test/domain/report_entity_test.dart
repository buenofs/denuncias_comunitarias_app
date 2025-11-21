import 'package:flutter_test/flutter_test.dart';
import 'package:denuncias_comunitarias_app/domain/entities/report.dart';
import 'package:denuncias_comunitarias_app/domain/entities/user.dart';
import 'package:denuncias_comunitarias_app/domain/enums/report_category.dart';
import 'package:denuncias_comunitarias_app/domain/enums/report_status.dart';

void main() {
  group('Report Entity', () {
    test('deve criar um Report com valores válidos', () {
      // Arrange: preparar os dados de teste
      final user = User(
        id: 'user_1',
        name: 'João Silva',
        email: 'joao@exemplo.com',
        createdAt: DateTime.now(),
      );

      final report = Report(
        id: 'report_1',
        title: 'Buraco na rua',
        description: 'Grande buraco na Avenida Central',
        category: ReportCategory.buracoNaVia,
        latitude: -23.5505,
        longitude: -46.6333,
        createdAt: DateTime.now(),
        createdBy: user,
      );

      // Assert: verificar se os campos foram preenchidos corretamente
      expect(report.id, 'report_1');
      expect(report.title, 'Buraco na rua');
      expect(report.description, 'Grande buraco na Avenida Central');
      expect(report.category, ReportCategory.buracoNaVia);
      expect(report.latitude, -23.5505);
      expect(report.longitude, -46.6333);
      expect(report.createdBy, user);
    });

    test('deve ter status pending por padrão quando não especificado', () {
      // Arrange
      final user = User(
        id: 'user_1',
        name: 'Maria',
        createdAt: DateTime.now(),
      );

      // Act: criar report sem especificar status
      final report = Report(
        id: 'report_2',
        title: 'Poste apagado',
        description: 'Poste sem luz',
        category: ReportCategory.iluminacaoPublica,
        latitude: -23.5505,
        longitude: -46.6333,
        createdAt: DateTime.now(),
        createdBy: user,
      );

      // Assert: verificar que o status padrão é pending
      expect(report.status, ReportStatus.pending);
    });

    test('deve ter lista de feedbacks vazia por padrão', () {
      // Arrange
      final user = User(
        id: 'user_1',
        name: 'Pedro',
        createdAt: DateTime.now(),
      );

      // Act
      final report = Report(
        id: 'report_3',
        title: 'Lixo acumulado',
        description: 'Muito lixo na praça',
        category: ReportCategory.lixoOuEntulho,
        latitude: -23.5505,
        longitude: -46.6333,
        createdAt: DateTime.now(),
        createdBy: user,
      );

      // Assert: verificar que a lista de feedbacks está vazia
      expect(report.feedbacks, isEmpty);
    });
  });
}


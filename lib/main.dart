import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:denuncias_comunitarias_app/data/repositories/json_report_repository.dart';
import 'package:denuncias_comunitarias_app/data/services/mock_location_service.dart';
import 'package:denuncias_comunitarias_app/data/services/mock_notification_service.dart';
import 'package:denuncias_comunitarias_app/domain/repositories/report_repository.dart';
import 'package:denuncias_comunitarias_app/domain/services/location_service.dart';
import 'package:denuncias_comunitarias_app/domain/services/notification_service.dart';
import 'package:denuncias_comunitarias_app/domain/usecases/create_report_usecase.dart';
import 'package:denuncias_comunitarias_app/domain/usecases/get_reports_usecase.dart';
import 'package:denuncias_comunitarias_app/domain/usecases/get_report_details_usecase.dart';
import 'package:denuncias_comunitarias_app/domain/usecases/update_report_status_usecase.dart';
import 'package:denuncias_comunitarias_app/domain/usecases/send_feedback_usecase.dart';
import 'package:denuncias_comunitarias_app/presentation/controllers/report_list_controller.dart';
import 'package:denuncias_comunitarias_app/presentation/controllers/report_form_controller.dart';
import 'package:denuncias_comunitarias_app/presentation/controllers/report_detail_controller.dart';
import 'package:denuncias_comunitarias_app/presentation/pages/report_list_page.dart';
import 'package:denuncias_comunitarias_app/presentation/pages/report_form_page.dart';
import 'package:denuncias_comunitarias_app/presentation/pages/report_detail_page.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Criar instâncias do repositório e use cases
    // Em um projeto acadêmico simples, fazemos isso diretamente no main
    // Usando JSON ao invés de SQLite (muito mais simples e funciona em web!)
    final ReportRepository repository = JsonReportRepository();
    
    final createReportUseCase = CreateReportUseCase(repository);
    final getReportsUseCase = GetReportsUseCase(repository);
    final getReportDetailsUseCase = GetReportDetailsUseCase(repository);
    final updateReportStatusUseCase = UpdateReportStatusUseCase(repository);
    final sendFeedbackUseCase = SendFeedbackUseCase(repository);

    // Criar instâncias dos serviços (mock para desenvolvimento)
    // No futuro, outro acadêmico pode substituir por implementações reais
    final LocationService locationService = MockLocationService();
    final NotificationService notificationService = MockNotificationService();

    // Criar instâncias dos controllers
    final reportListController = ReportListController(getReportsUseCase);
    final reportFormController = ReportFormController(
      createReportUseCase,
      locationService,
      notificationService,
    );
    final reportDetailController = ReportDetailController(
      getReportDetailsUseCase,
      updateReportStatusUseCase,
      sendFeedbackUseCase,
      notificationService,
    );

    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: reportListController),
        ChangeNotifierProvider.value(value: reportFormController),
        ChangeNotifierProvider.value(value: reportDetailController),
      ],
      child: MaterialApp(
        title: 'Denúncias Comunitárias',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const ReportListPage(),
          '/new-report': (context) => const ReportFormPage(),
          '/report-details': (context) => const ReportDetailPage(),
        },
      ),
    );
  }
}

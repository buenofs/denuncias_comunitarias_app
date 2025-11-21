// LAYOUT PROVISÓRIO - Esse layout pode ser completamente refeito.
// O importante é manter o uso dos controllers (Provider.of, Consumer, etc.).
// Ryan, pode apagar o layout atual e reconstruir toda a parte visual por cima.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/report_list_controller.dart';
import '../../domain/enums/report_category.dart';
import '../../domain/enums/report_status.dart';

class ReportListPage extends StatefulWidget {
  const ReportListPage({super.key});

  @override
  State<ReportListPage> createState() => _ReportListPageState();
}

class _ReportListPageState extends State<ReportListPage> {
  @override
  void initState() {
    super.initState();
    // Carregar denúncias ao abrir a tela
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReportListController>().loadReports();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Denúncias Comunitárias'),
      ),
      body: Consumer<ReportListController>(
        builder: (context, controller, child) {
          if (controller.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(controller.errorMessage!),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => controller.loadReports(),
                    child: const Text('Tentar novamente'),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Filtros simples
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Expanded(
                      child: DropdownButton<ReportCategory?>(
                        value: controller.selectedCategory,
                        hint: const Text('Categoria'),
                        items: [
                          const DropdownMenuItem<ReportCategory?>(
                            value: null,
                            child: Text('Todas'),
                          ),
                          ...ReportCategory.values.map((cat) {
                            return DropdownMenuItem<ReportCategory?>(
                              value: cat,
                              child: Text(cat.label),
                            );
                          }),
                        ],
                        onChanged: (value) {
                          controller.setCategoryFilter(value);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButton<ReportStatus?>(
                        value: controller.selectedStatus,
                        hint: const Text('Status'),
                        items: [
                          const DropdownMenuItem<ReportStatus?>(
                            value: null,
                            child: Text('Todos'),
                          ),
                          ...ReportStatus.values.map((status) {
                            return DropdownMenuItem<ReportStatus?>(
                              value: status,
                              child: Text(status.label),
                            );
                          }),
                        ],
                        onChanged: (value) {
                          controller.setStatusFilter(value);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              // Lista de denúncias
              Expanded(
                child: controller.reports.isEmpty
                    ? const Center(child: Text('Nenhuma denúncia encontrada'))
                    : ListView.builder(
                        itemCount: controller.reports.length,
                        itemBuilder: (context, index) {
                          final report = controller.reports[index];
                          return ListTile(
                            title: Text(report.title),
                            subtitle: Text(
                              '${report.category.label} - ${report.status.label}',
                            ),
                            trailing: const Icon(Icons.arrow_forward),
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                '/report-details',
                                arguments: report.id,
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/new-report');
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

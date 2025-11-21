// LAYOUT PROVISÓRIO - Esse layout pode ser completamente refeito.
// O importante é manter o uso dos controllers (Provider.of, Consumer, etc.).
// Ryan, pode apagar o layout atual e reconstruir toda a parte visual por cima.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/report_detail_controller.dart';
import '../../domain/enums/report_status.dart';
import '../../domain/entities/user.dart';

class ReportDetailPage extends StatefulWidget {
  const ReportDetailPage({super.key});

  @override
  State<ReportDetailPage> createState() => _ReportDetailPageState();
}

class _ReportDetailPageState extends State<ReportDetailPage> {
  final _ratingController = TextEditingController();
  final _commentController = TextEditingController();

  // Usuário fixo para exemplo (em produção viria de autenticação)
  final _currentUser = User(
    id: 'user_current',
    name: 'Usuário Atual',
    email: 'usuario@exemplo.com',
    createdAt: DateTime.now(),
  );

  @override
  void dispose() {
    _ratingController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _sendFeedback() async {
    final controller = context.read<ReportDetailController>();
    final rating = int.tryParse(_ratingController.text);

    if (rating == null || rating < 1 || rating > 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Avaliação deve ser entre 1 e 5')),
      );
      return;
    }

    await controller.sendFeedback(
      rating: rating,
      comment: _commentController.text.isEmpty
          ? null
          : _commentController.text,
      currentUser: _currentUser,
    );

    if (mounted && controller.errorMessage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Feedback enviado com sucesso!')),
      );
      _ratingController.clear();
      _commentController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Obter o ID da denúncia passado como argumento
    final reportId = ModalRoute.of(context)?.settings.arguments as String?;

    if (reportId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detalhes')),
        body: const Center(child: Text('ID da denúncia não fornecido')),
      );
    }

    // Carregar denúncia ao abrir a tela
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReportDetailController>().loadReport(reportId);
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes da Denúncia'),
      ),
      body: Consumer<ReportDetailController>(
        builder: (context, controller, child) {
          if (controller.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.errorMessage != null && controller.report == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(controller.errorMessage!),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => controller.loadReport(reportId),
                    child: const Text('Tentar novamente'),
                  ),
                ],
              ),
            );
          }

          final report = controller.report;
          if (report == null) {
            return const Center(child: Text('Denúncia não encontrada'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Título
                Text(
                  report.title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),

                // Categoria e Status
                Row(
                  children: [
                    Chip(label: Text(report.category.label)),
                    const SizedBox(width: 8),
                    Chip(
                      label: Text(report.status.label),
                      backgroundColor: Colors.blue.shade100,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Descrição
                const Text(
                  'Descrição:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(report.description),
                const SizedBox(height: 16),

                // Localização
                const Text(
                  'Localização:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text('Lat: ${report.latitude}, Lng: ${report.longitude}'),
                const SizedBox(height: 16),

                // Botões para mudar status
                const Text(
                  'Ações:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    ElevatedButton(
                      onPressed: controller.isUpdatingStatus
                          ? null
                          : () => controller.updateStatus(
                                ReportStatus.underReview,
                              ),
                      child: const Text('Em Análise'),
                    ),
                    ElevatedButton(
                      onPressed: controller.isUpdatingStatus
                          ? null
                          : () => controller.updateStatus(
                                ReportStatus.inProgress,
                              ),
                      child: const Text('Em Andamento'),
                    ),
                    ElevatedButton(
                      onPressed: controller.isUpdatingStatus
                          ? null
                          : () => controller.updateStatus(
                                ReportStatus.resolved,
                              ),
                      child: const Text('Resolvido'),
                    ),
                  ],
                ),
                if (controller.isUpdatingStatus)
                  const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: CircularProgressIndicator(),
                  ),
                const SizedBox(height: 24),

                // Feedbacks
                const Text(
                  'Feedbacks:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                if (report.feedbacks.isEmpty)
                  const Text('Nenhum feedback ainda')
                else
                  ...report.feedbacks.map((feedback) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text('Avaliação: ${feedback.rating}/5'),
                        subtitle: feedback.comment != null
                            ? Text(feedback.comment!)
                            : null,
                        trailing: Text(
                          feedback.createdBy.name,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    );
                  }),
                const SizedBox(height: 24),

                // Formulário de feedback
                const Text(
                  'Enviar Feedback:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _ratingController,
                  decoration: const InputDecoration(
                    labelText: 'Avaliação (1-5)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _commentController,
                  decoration: const InputDecoration(
                    labelText: 'Comentário (opcional)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: controller.isSendingFeedback ? null : _sendFeedback,
                  child: controller.isSendingFeedback
                      ? const CircularProgressIndicator()
                      : const Text('Enviar Feedback'),
                ),
                if (controller.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      controller.errorMessage!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}


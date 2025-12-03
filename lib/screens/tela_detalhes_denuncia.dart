import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../armazenamento_denuncias.dart';

class TelaDetalhesDenuncia extends StatefulWidget {
  const TelaDetalhesDenuncia({super.key});

  @override
  State<TelaDetalhesDenuncia> createState() => _TelaDetalhesDenunciaState();
}

class _TelaDetalhesDenunciaState extends State<TelaDetalhesDenuncia> {
  final TextEditingController _commentController = TextEditingController();
  int _rating = 5;
  bool _isSavingFeedback = false;

  Color _getStatusColor(StatusDenuncia status) {
    switch (status) {
      case StatusDenuncia.pending:
        return Colors.orange;
      case StatusDenuncia.underReview:
        return Colors.blue;
      case StatusDenuncia.inProgress:
        return Colors.purple;
      case StatusDenuncia.resolved:
        return Colors.green;
      case StatusDenuncia.rejected:
        return Colors.red;
    }
  }

  IconData _getStatusIcon(StatusDenuncia status) {
    switch (status) {
      case StatusDenuncia.pending:
        return Icons.pending;
      case StatusDenuncia.underReview:
        return Icons.search;
      case StatusDenuncia.inProgress:
        return Icons.build;
      case StatusDenuncia.resolved:
        return Icons.check_circle;
      case StatusDenuncia.rejected:
        return Icons.cancel;
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ArmazenamentoDenuncias>();
    if (store.usuarioAtual == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, '/');
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final reportId = ModalRoute.of(context)?.settings.arguments as String?;
    if (reportId == null) {
      return const Scaffold(
        body: Center(child: Text('Denúncia não encontrada.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes da denúncia'),
        actions: [
          IconButton(
            icon: const Icon(Icons.map),
            onPressed: () {
              Navigator.pushNamed(
                context,
                '/map',
                arguments: {'focusReportId': reportId},
              );
            },
          ),
        ],
      ),
      body: Consumer<ArmazenamentoDenuncias>(
        builder: (context, store, child) {
          final report = store.obterDenunciaPorId(reportId);
          if (report == null) {
            return const Center(child: Text('Denúncia não encontrada.'));
          }

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (report.photoPath != null)
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(20),
                      bottomRight: Radius.circular(20),
                    ),
                    child: Image.file(
                      File(report.photoPath!),
                      height: 250,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 250,
                        color: Colors.grey.shade200,
                        child: const Center(
                          child: Icon(Icons.broken_image, size: 48),
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        report.title,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        report.description,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Chip(
                            avatar: const Icon(Icons.category, size: 18),
                            label: Text(report.category.label),
                            backgroundColor: Colors.blue.shade50,
                            labelStyle: const TextStyle(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Chip(
                            avatar: Icon(
                              _getStatusIcon(report.status),
                              size: 18,
                              color: _getStatusColor(report.status),
                            ),
                            label: Text(report.status.label),
                            backgroundColor: _getStatusColor(report.status).withOpacity(0.1),
                            labelStyle: TextStyle(
                              fontWeight: FontWeight.w500,
                              color: _getStatusColor(report.status),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.location_on, color: Colors.red),
                          title: const Text('Localização'),
                          subtitle: Text(
                            '${report.latitude.toStringAsFixed(6)}, ${report.longitude.toStringAsFixed(6)}',
                            style: const TextStyle(fontFamily: 'monospace'),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.map),
                            onPressed: () {
                              Navigator.pushNamed(
                                context,
                                '/map',
                                arguments: {'focusReportId': reportId},
                              );
                            },
                            tooltip: 'Ver no mapa',
                          ),
                        ),
                      ),
                      if (store.ehAdmin) ...[
                        const SizedBox(height: 16),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.edit, size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Atualizar status',
                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: StatusDenuncia.values.map((status) {
                                    return FilterChip(
                                      label: Text(status.label),
                                      selected: report.status == status,
                                      onSelected: (_) async {
                                        final messenger = ScaffoldMessenger.of(context);
                                        await store.atualizarStatus(report.id, status);
                                        if (!mounted) return;
                                        messenger.showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Status atualizado para ${status.label}.',
                                            ),
                                          ),
                                        );
                                      },
                                      selectedColor: _getStatusColor(status).withOpacity(0.2),
                                      checkmarkColor: _getStatusColor(status),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.feedback, size: 20),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Feedbacks',
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              if (report.feedbacks.isEmpty)
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 16),
                                  child: Text(
                                    'Nenhum feedback registrado.',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                )
                              else
                                ...report.feedbacks.reversed.toList().asMap().entries.map(
                                  (entry) {
                                    final index = report.feedbacks.length - 1 - entry.key;
                                    final feedback = entry.value;
                                    return Card(
                                      margin: const EdgeInsets.only(bottom: 12),
                                      color: Colors.grey.shade50,
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          ListTile(
                                            leading: CircleAvatar(
                                              backgroundColor: Colors.blue.shade100,
                                              child: Text(
                                                feedback.rating.toString(),
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.blue,
                                                ),
                                              ),
                                            ),
                                            title: Text(
                                              feedback.comment ?? 'Sem comentário',
                                              style: const TextStyle(fontWeight: FontWeight.w500),
                                            ),
                                            subtitle: Text(
                                              'Enviado em ${feedback.createdAt.day}/${feedback.createdAt.month}/${feedback.createdAt.year}',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey.shade600,
                                              ),
                                            ),
                                          ),
                                          if (feedback.resposta != null) ...[
                                            Padding(
                                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                                              child: Container(
                                                padding: const EdgeInsets.all(12),
                                                decoration: BoxDecoration(
                                                  color: Colors.green.shade50,
                                                  borderRadius: BorderRadius.circular(8),
                                                  border: Border.all(
                                                    color: Colors.green.shade200,
                                                    width: 1,
                                                  ),
                                                ),
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        Icon(
                                                          Icons.admin_panel_settings,
                                                          size: 16,
                                                          color: Colors.green.shade700,
                                                        ),
                                                        const SizedBox(width: 6),
                                                        Text(
                                                          'Resposta do Admin',
                                                          style: TextStyle(
                                                            fontSize: 12,
                                                            fontWeight: FontWeight.bold,
                                                            color: Colors.green.shade700,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    const SizedBox(height: 6),
                                                    Text(
                                                      feedback.resposta!,
                                                      style: const TextStyle(fontSize: 14),
                                                    ),
                                                    if (feedback.respostaData != null) ...[
                                                      const SizedBox(height: 4),
                                                      Text(
                                                        'Respondido em ${feedback.respostaData!.day}/${feedback.respostaData!.month}/${feedback.respostaData!.year}',
                                                        style: TextStyle(
                                                          fontSize: 11,
                                                          color: Colors.grey.shade600,
                                                        ),
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                          if (store.ehAdmin && feedback.resposta == null) ...[
                                            Padding(
                                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                                              child: _FormularioResposta(
                                                denunciaId: reportId,
                                                feedbackIndex: index,
                                                store: store,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    );
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),
                      if (store.ehUsuario) ...[
                        const SizedBox(height: 16),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.rate_review, size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Enviar feedback',
                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    const Text('Nota:', style: TextStyle(fontWeight: FontWeight.w500)),
                                    const SizedBox(width: 12),
                                    DropdownButton<int>(
                                      value: _rating,
                                      items: List.generate(
                                        5,
                                        (index) => DropdownMenuItem(
                                          value: index + 1,
                                          child: Row(
                                            children: [
                                              Text('${index + 1}'),
                                              const SizedBox(width: 4),
                                              Icon(Icons.star, size: 16, color: Colors.amber),
                                            ],
                                          ),
                                        ),
                                      ),
                                      onChanged: (value) {
                                        if (value != null) {
                                          setState(() => _rating = value);
                                        }
                                      },
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: _commentController,
                                  decoration: const InputDecoration(
                                    labelText: 'Comentário (opcional)',
                                    border: OutlineInputBorder(),
                                  ),
                                  maxLines: 3,
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: double.infinity,
                                  child: FilledButton.icon(
                                    onPressed: _isSavingFeedback
                                        ? null
                                        : () async {
                                            final messenger = ScaffoldMessenger.of(context);
                                            setState(() => _isSavingFeedback = true);
                                            await store.adicionarFeedback(
                                              id: report.id,
                                              rating: _rating,
                                              comment: _commentController.text.trim().isEmpty
                                                  ? null
                                                  : _commentController.text.trim(),
                                            );
                                            if (!mounted) return;
                                            setState(() => _isSavingFeedback = false);
                                            _commentController.clear();
                                            messenger.showSnackBar(
                                              const SnackBar(content: Text('Feedback enviado.')),
                                            );
                                          },
                                    icon: _isSavingFeedback
                                        ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(strokeWidth: 2),
                                          )
                                        : const Icon(Icons.send),
                                    label: Text(
                                      _isSavingFeedback ? 'Enviando...' : 'Enviar feedback',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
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

class _FormularioResposta extends StatefulWidget {
  const _FormularioResposta({
    required this.denunciaId,
    required this.feedbackIndex,
    required this.store,
  });

  final String denunciaId;
  final int feedbackIndex;
  final ArmazenamentoDenuncias store;

  @override
  State<_FormularioResposta> createState() => _FormularioRespostaState();
}

class _FormularioRespostaState extends State<_FormularioResposta> {
  final TextEditingController _respostaController = TextEditingController();
  bool _isEnviando = false;

  @override
  void dispose() {
    _respostaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _respostaController,
          decoration: InputDecoration(
            labelText: 'Responder feedback',
            hintText: 'Digite sua resposta...',
            border: const OutlineInputBorder(),
            suffixIcon: IconButton(
              icon: const Icon(Icons.send),
              onPressed: _isEnviando
                  ? null
                  : () async {
                      if (_respostaController.text.trim().isEmpty) return;
                      setState(() => _isEnviando = true);
                      await widget.store.responderFeedback(
                        denunciaId: widget.denunciaId,
                        feedbackIndex: widget.feedbackIndex,
                        resposta: _respostaController.text.trim(),
                      );
                      if (!mounted) return;
                      setState(() => _isEnviando = false);
                      _respostaController.clear();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Resposta enviada.')),
                      );
                    },
            ),
          ),
          maxLines: 2,
          enabled: !_isEnviando,
        ),
      ],
    );
  }
}

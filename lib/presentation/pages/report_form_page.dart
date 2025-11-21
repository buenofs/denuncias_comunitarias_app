// LAYOUT PROVISÓRIO - Esse layout pode ser completamente refeito
// O importante é manter o uso dos controllers (Provider.of, Consumer, etc.).
// Ryan, pode apagar o layout atual e reconstruir toda a parte visual por cima.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/report_form_controller.dart';
import '../../domain/enums/report_category.dart';
import '../../domain/entities/user.dart';

class ReportFormPage extends StatefulWidget {
  const ReportFormPage({super.key});

  @override
  State<ReportFormPage> createState() => _ReportFormPageState();
}

class _ReportFormPageState extends State<ReportFormPage> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();

  // Usuário fixo para exemplo (em produção viria de autenticação)
  final _currentUser = User(
    id: 'user_current',
    name: 'Usuário Atual',
    email: 'usuario@exemplo.com',
    createdAt: DateTime.now(),
  );

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final controller = context.read<ReportFormController>();

    // Atualizar campos do controller
    controller.updateTitle(_titleController.text);
    controller.updateDescription(_descriptionController.text);

    final lat = double.tryParse(_latitudeController.text);
    final lng = double.tryParse(_longitudeController.text);
    if (lat != null && lng != null) {
      controller.updateLocation(lat, lng);
    }

    // Submeter
    final success = await controller.submit(_currentUser);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Denúncia criada com sucesso!')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nova Denúncia'),
      ),
      body: Consumer<ReportFormController>(
        builder: (context, controller, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Título
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Título',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) => controller.updateTitle(value),
                ),
                const SizedBox(height: 16),

                // Descrição
                TextField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Descrição',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 4,
                  onChanged: (value) => controller.updateDescription(value),
                ),
                const SizedBox(height: 16),

                // Categoria
                DropdownButtonFormField<ReportCategory>(
                  value: controller.selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Categoria',
                    border: OutlineInputBorder(),
                  ),
                  items: ReportCategory.values.map((cat) {
                    return DropdownMenuItem<ReportCategory>(
                      value: cat,
                      child: Text(cat.label),
                    );
                  }).toList(),
                  onChanged: (value) => controller.updateCategory(value),
                ),
                const SizedBox(height: 16),

                // Localização (simples, pode ser digitada)
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _latitudeController,
                        decoration: const InputDecoration(
                          labelText: 'Latitude',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _longitudeController,
                        decoration: const InputDecoration(
                          labelText: 'Longitude',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () {
                    // Valores de exemplo (São Paulo)
                    _latitudeController.text = '-23.5505';
                    _longitudeController.text = '-46.6333';
                    controller.updateLocation(-23.5505, -46.6333);
                  },
                  child: const Text('Usar localização de exemplo'),
                ),
                const SizedBox(height: 16),

                // Mensagem de erro
                if (controller.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: Text(
                      controller.errorMessage!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),

                // Botão de envio
                ElevatedButton(
                  onPressed: controller.isSubmitting ? null : _submit,
                  child: controller.isSubmitting
                      ? const CircularProgressIndicator()
                      : const Text('Criar Denúncia'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}


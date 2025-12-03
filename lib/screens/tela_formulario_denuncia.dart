import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../armazenamento_denuncias.dart';

class TelaFormularioDenuncia extends StatefulWidget {
  const TelaFormularioDenuncia({super.key});

  @override
  State<TelaFormularioDenuncia> createState() => _TelaFormularioDenunciaState();
}

class _TelaFormularioDenunciaState extends State<TelaFormularioDenuncia> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();
  final _picker = ImagePicker();

  CategoriaDenuncia? _category;
  XFile? _photo;
  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }

  Future<void> _selecionarFotoGaleria() async {
    final image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _photo = image);
    }
  }

  Future<void> _tirarFotoCamera() async {
    final image = await _picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      setState(() => _photo = image);
    }
  }

  Future<void> _usarLocalizacaoAtual() async {
    final store = context.read<ArmazenamentoDenuncias>();
    final position = await store.solicitarLocalizacaoAtual();
    if (!mounted) return;
    if (position == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível obter a localização atual.'),
        ),
      );
      return;
    }
    setState(() {
      _latitudeController.text = position.lat.toStringAsFixed(5);
      _longitudeController.text = position.lng.toStringAsFixed(5);
    });
  }

  Future<void> _selecionarLocalizacaoNoMapa() async {
    final result = await Navigator.pushNamed(
      context,
      '/map',
      arguments: {'select': true},
    );
    if (!mounted) return;
    if (result is LatLng) {
      setState(() {
        _latitudeController.text = result.latitude.toStringAsFixed(5);
        _longitudeController.text = result.longitude.toStringAsFixed(5);
      });
    }
  }

  Future<void> _enviar() async {
    final store = context.read<ArmazenamentoDenuncias>();
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    final category = _category;
    final latitude = double.tryParse(_latitudeController.text);
    final longitude = double.tryParse(_longitudeController.text);

    if (title.isEmpty ||
        description.isEmpty ||
        category == null ||
        latitude == null ||
        longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha todos os campos obrigatórios.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    await store.adicionarDenuncia(
      title: title,
      description: description,
      category: category,
      latitude: latitude,
      longitude: longitude,
      photoPath: _photo?.path,
    );
    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Denúncia registrada.')));
    Navigator.pop(context);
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
    if (!store.ehUsuario) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Apenas usuários podem criar denúncias.')),
        );
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Nova denúncia')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Título'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Descrição'),
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            InputDecorator(
              decoration: const InputDecoration(labelText: 'Categoria'),
              child: DropdownButton<CategoriaDenuncia>(
                value: _category,
                isExpanded: true,
                underline: const SizedBox.shrink(),
                hint: const Text('Selecione'),
                items: CategoriaDenuncia.values
                    .map(
                      (category) => DropdownMenuItem(
                        value: category,
                        child: Text(category.label),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _category = value),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _latitudeController,
                    decoration: const InputDecoration(labelText: 'Latitude'),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _longitudeController,
                    decoration: const InputDecoration(labelText: 'Longitude'),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _selecionarLocalizacaoNoMapa,
                    icon: const Icon(Icons.map),
                    label: const Text('Selecionar no mapa'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _usarLocalizacaoAtual,
                    icon: const Icon(Icons.my_location),
                    label: const Text('Usar localização atual'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _selecionarFotoGaleria,
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Galeria'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _tirarFotoCamera,
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Câmera'),
                  ),
                ),
              ],
            ),
            if (_photo != null) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(_photo!.path),
                  height: 160,
                  fit: BoxFit.cover,
                ),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _isSaving ? null : _enviar,
              icon: _isSaving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send),
              label: Text(_isSaving ? 'Salvando...' : 'Registrar denúncia'),
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum TipoUsuario { usuario, admin }

enum CategoriaDenuncia { buraco, iluminacao, lixo, vandalismo, outros }

extension CategoriaDenunciaLabel on CategoriaDenuncia {
  String get label {
    switch (this) {
      case CategoriaDenuncia.buraco:
        return 'Buraco';
      case CategoriaDenuncia.iluminacao:
        return 'Iluminação';
      case CategoriaDenuncia.lixo:
        return 'Lixo/Entulho';
      case CategoriaDenuncia.vandalismo:
        return 'Vandalismo';
      case CategoriaDenuncia.outros:
        return 'Outros';
    }
  }
}

enum StatusDenuncia { pending, underReview, inProgress, resolved, rejected }

extension StatusDenunciaLabel on StatusDenuncia {
  String get label {
    switch (this) {
      case StatusDenuncia.pending:
        return 'Pendente';
      case StatusDenuncia.underReview:
        return 'Em Análise';
      case StatusDenuncia.inProgress:
        return 'Em Andamento';
      case StatusDenuncia.resolved:
        return 'Resolvido';
      case StatusDenuncia.rejected:
        return 'Rejeitado';
    }
  }
}

class FeedbackDenuncia {
  FeedbackDenuncia({
    required this.rating,
    this.comment,
    required this.createdAt,
    this.resposta,
    this.respostaData,
  });

  final int rating;
  final String? comment;
  final DateTime createdAt;
  final String? resposta;
  final DateTime? respostaData;

  Map<String, dynamic> toJson() => {
    'rating': rating,
    'comment': comment,
    'createdAt': createdAt.toIso8601String(),
    'resposta': resposta,
    'respostaData': respostaData?.toIso8601String(),
  };

  factory FeedbackDenuncia.fromJson(Map<String, dynamic> json) => FeedbackDenuncia(
    rating: json['rating'] as int,
    comment: json['comment'] as String?,
    createdAt: DateTime.parse(json['createdAt'] as String),
    resposta: json['resposta'] as String?,
    respostaData: json['respostaData'] != null
        ? DateTime.parse(json['respostaData'] as String)
        : null,
  );
}

class Denuncia {
  Denuncia({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.status,
    required this.latitude,
    required this.longitude,
    required this.createdAt,
    this.updatedAt,
    this.photoPath,
    List<FeedbackDenuncia>? feedbacks,
  }) : feedbacks = feedbacks ?? [];

  final String id;
  final String title;
  final String description;
  final CategoriaDenuncia category;
  final StatusDenuncia status;
  final double latitude;
  final double longitude;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? photoPath;
  final List<FeedbackDenuncia> feedbacks;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'category': category.name,
    'status': status.name,
    'latitude': latitude,
    'longitude': longitude,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
    'photoPath': photoPath,
    'feedbacks': feedbacks.map((f) => f.toJson()).toList(),
  };

  factory Denuncia.fromJson(Map<String, dynamic> json) => Denuncia(
    id: json['id'] as String,
    title: json['title'] as String,
    description: json['description'] as String,
    category: CategoriaDenuncia.values.firstWhere(
      (c) => c.name == json['category'],
    ),
    status: StatusDenuncia.values.firstWhere((s) => s.name == json['status']),
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: json['updatedAt'] != null
        ? DateTime.parse(json['updatedAt'] as String)
        : null,
    photoPath: json['photoPath'] as String?,
    feedbacks: (json['feedbacks'] as List<dynamic>)
        .map((f) => FeedbackDenuncia.fromJson(f as Map<String, dynamic>))
        .toList(),
  );

  Denuncia copyWith({
    StatusDenuncia? status,
    List<FeedbackDenuncia>? feedbacks,
    DateTime? updatedAt,
  }) {
    return Denuncia(
      id: id,
      title: title,
      description: description,
      category: category,
      status: status ?? this.status,
      latitude: latitude,
      longitude: longitude,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      photoPath: photoPath,
      feedbacks: feedbacks ?? this.feedbacks,
    );
  }
}

class ArmazenamentoDenuncias extends ChangeNotifier {
  static const _storageKey = 'reports_storage_v1';

  List<Denuncia> _reports = [];
  bool _isLoading = false;
  CategoriaDenuncia? _filterCategory;
  StatusDenuncia? _filterStatus;
  TipoUsuario? _usuarioAtual;

  bool get estaCarregando => _isLoading;
  CategoriaDenuncia? get filtroCategoria => _filterCategory;
  StatusDenuncia? get filtroStatus => _filterStatus;
  TipoUsuario? get usuarioAtual => _usuarioAtual;
  bool get ehAdmin => _usuarioAtual == TipoUsuario.admin;
  bool get ehUsuario => _usuarioAtual == TipoUsuario.usuario;

  List<Denuncia> get denuncias {
    var result = List<Denuncia>.from(_reports);
    if (_filterCategory != null) {
      result = result
          .where((report) => report.category == _filterCategory)
          .toList();
    }
    if (_filterStatus != null) {
      result = result
          .where((report) => report.status == _filterStatus)
          .toList();
    }
    result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return result;
  }

  List<Denuncia> get todasDenuncias => List.unmodifiable(_reports);

  Future<void> carregarDenuncias() async {
    _isLoading = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null) {
      _reports = _denunciasIniciais();
      await _salvarDenuncias();
    } else {
      final decoded = jsonDecode(raw) as List<dynamic>;
      _reports = decoded
          .map((item) => Denuncia.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> adicionarDenuncia({
    required String title,
    required String description,
    required CategoriaDenuncia category,
    required double latitude,
    required double longitude,
    String? photoPath,
  }) async {
    final report = Denuncia(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      description: description,
      category: category,
      status: StatusDenuncia.pending,
      latitude: latitude,
      longitude: longitude,
      createdAt: DateTime.now(),
      photoPath: photoPath,
    );
    _reports.add(report);
    await _salvarDenuncias();
    notifyListeners();
  }

  Future<void> atualizarStatus(String id, StatusDenuncia novoStatus) async {
    final index = _reports.indexWhere((report) => report.id == id);
    if (index == -1) return;
    _reports[index] = _reports[index].copyWith(
      status: novoStatus,
      updatedAt: DateTime.now(),
    );
    await _salvarDenuncias();
    notifyListeners();
  }

  Future<void> adicionarFeedback({
    required String id,
    required int rating,
    String? comment,
  }) async {
    final index = _reports.indexWhere((report) => report.id == id);
    if (index == -1) return;
    final feedbacks = List<FeedbackDenuncia>.from(_reports[index].feedbacks)
      ..add(
        FeedbackDenuncia(
          rating: rating,
          comment: comment,
          createdAt: DateTime.now(),
        ),
      );
    _reports[index] = _reports[index].copyWith(
      feedbacks: feedbacks,
      updatedAt: DateTime.now(),
    );
    await _salvarDenuncias();
    notifyListeners();
  }

  Future<void> responderFeedback({
    required String denunciaId,
    required int feedbackIndex,
    required String resposta,
  }) async {
    final denunciaIndex = _reports.indexWhere((report) => report.id == denunciaId);
    if (denunciaIndex == -1) return;
    
    final feedbacks = List<FeedbackDenuncia>.from(_reports[denunciaIndex].feedbacks);
    if (feedbackIndex >= feedbacks.length) return;
    
    final feedbackAtual = feedbacks[feedbackIndex];
    feedbacks[feedbackIndex] = FeedbackDenuncia(
      rating: feedbackAtual.rating,
      comment: feedbackAtual.comment,
      createdAt: feedbackAtual.createdAt,
      resposta: resposta,
      respostaData: DateTime.now(),
    );
    
    _reports[denunciaIndex] = _reports[denunciaIndex].copyWith(
      feedbacks: feedbacks,
      updatedAt: DateTime.now(),
    );
    await _salvarDenuncias();
    notifyListeners();
  }

  Denuncia? obterDenunciaPorId(String id) {
    try {
      return _reports.firstWhere((report) => report.id == id);
    } catch (_) {
      return null;
    }
  }

  void definirFiltroCategoria(CategoriaDenuncia? categoria) {
    _filterCategory = categoria;
    notifyListeners();
  }

  void definirFiltroStatus(StatusDenuncia? status) {
    _filterStatus = status;
    notifyListeners();
  }

  void limparFiltros() {
    _filterCategory = null;
    _filterStatus = null;
    notifyListeners();
  }

  void fazerLogin(TipoUsuario tipo) {
    _usuarioAtual = tipo;
    notifyListeners();
  }

  void fazerLogout() {
    _usuarioAtual = null;
    notifyListeners();
  }

  Future<({double lat, double lng})?> solicitarLocalizacaoAtual() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return null;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return null;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      return null;
    }

    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    return (lat: position.latitude, lng: position.longitude);
  }

  Future<void> _salvarDenuncias() async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(_reports.map((report) => report.toJson()).toList());
    await prefs.setString(_storageKey, data);
  }

  List<Denuncia> _denunciasIniciais() {
    final now = DateTime.now();
    return [
      Denuncia(
        id: 'seed-1',
        title: 'Buraco na Av. Júlio',
        description: 'Buraco largo próximo ao cruzamento principal.',
        category: CategoriaDenuncia.buraco,
        status: StatusDenuncia.pending,
        latitude: -29.167,
        longitude: -51.179,
        createdAt: now,
      ),
      Denuncia(
        id: 'seed-2',
        title: 'Poste apagado',
        description: 'Iluminação sem funcionar há dias na Rua Sinimbu.',
        category: CategoriaDenuncia.iluminacao,
        status: StatusDenuncia.underReview,
        latitude: -29.1655,
        longitude: -51.182,
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
    ];
  }
}

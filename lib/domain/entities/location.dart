/// Representa uma localização geográfica.
/// Usada para registrar a posição de uma denúncia.
class Location {
  final double latitude;
  final double longitude;
  final String? description;

  Location({
    required this.latitude,
    required this.longitude,
    this.description,
  });
}


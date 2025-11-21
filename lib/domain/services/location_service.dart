import '../entities/location.dart';

/// Interface para obter a localização atual do usuário.
/// 
/// Esta interface permite que o app registre ocorrências geolocalizadas.
/// 
/// Para o frontend/UI:
/// - Aqui é onde a UI pode integrar com localização real (GPS) e mostrar no mapa.
/// - Hoje o serviço apenas devolve uma coordenada fixa pra fins de teste.
/// - Aqui da prao criar uma implementação real usando plugins como geolocator.
abstract class LocationService {
  /// Obtém a localização atual do usuário.
  /// Retorna uma Location com latitude e longitude.
  Future<Location> getCurrentLocation();
}


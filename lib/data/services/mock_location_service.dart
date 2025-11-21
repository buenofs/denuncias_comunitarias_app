import '../../domain/services/location_service.dart';
import '../../domain/entities/location.dart';

/// Implementação MOCK do LocationService.
/// 
/// Essa é APENAS uma implementação simulada pra fins de teste.
/// 
/// IMPORTANTE: Isso retorna uma localização FIXA e não usa GPS real.
/// 
/// Para integração real com GPS:
/// - Pode criar uma nova implementação de LocationService
/// - Usando plugins como geolocator ou location
/// - A lógica de negócio (controllers, use cases) continuará funcionando sem alterações
class MockLocationService implements LocationService {
  @override
  Future<Location> getCurrentLocation() async {
    // Simula um pequeno delay de rede/GPS
    await Future.delayed(const Duration(milliseconds: 500));

    // Retorna uma localização fixa (exemplo: centro de uma cidade)
    // Coordenadas de exemplo: aproximadamente centro de Caxias do Sul, RS
    return Location(
      latitude: -29.167,
      longitude: -51.179,
      description: 'Localização simulada (centro da cidade)',
    );
  }
}


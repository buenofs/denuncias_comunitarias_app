import '../../domain/services/notification_service.dart';

/// Implementação MOCK do NotificationService.
/// 
/// Essa é uma implementação simulada para fins de teste.
/// 
/// IMPORTANTE: Isso apenas imprime no console e não envia notificações reais.
/// 
/// Pra integração real com notificações:
/// - Pode criar uma nova implementação de NotificationService
/// - Usando plugins como flutter_local_notifications para notificações locais
/// - Ou integrando com sistemas de push notifications (Firebase Cloud Messaging, etc.)
/// - A lógica de negócio (controllers, use cases) continuará funcionando sem alterações
class MockNotificationService implements NotificationService {
  // Lista em memória para simular histórico de notificações (opcional, para debug)
  final List<Map<String, String>> _notificationHistory = [];

  @override
  Future<void> sendNotification({
    required String title,
    required String body,
  }) async {
    // Simula um pequeno delay de processamento
    await Future.delayed(const Duration(milliseconds: 100));

    // Registra a notificação no histórico (para debug/testes)
    _notificationHistory.add({
      'title': title,
      'body': body,
      'timestamp': DateTime.now().toIso8601String(),
    });

    // Imprime no console (simulação de notificação)
    print('🔔 Notificação enviada: [$title] - $body');

    // Em uma implementação real, aqui seria:
    // - Mostrar notificação local usando flutter_local_notifications
    // - Ou enviar push notification via Firebase/outro serviço
  }

  /// Retorna o histórico de notificações (útil para testes/debug).
  List<Map<String, String>> get notificationHistory => List.unmodifiable(_notificationHistory);

  /// Limpa o histórico de notificações (útil para testes).
  void clearHistory() {
    _notificationHistory.clear();
  }
}


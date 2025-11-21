/// Interface para enviar notificações ao usuário.
/// 
/// Esta interface permite que o app informe o usuário sobre mudanças importantes,
/// como alterações no status de uma denúncia.
/// 
/// Para o frontend/UI:
/// - Aqui é onde o app pode integrar com notificações locais ou push.
/// - Hoje o serviço apenas imprime/guarda o conteúdo da notificação pra fins de simulação.
/// - No futuro, a gente pode criar uma implementação real usando plugins como
///   flutter_local_notifications ou sistemas de push notifications.
abstract class NotificationService {
  /// Envia uma notificação ao usuário.
  /// 
  /// [title] - Título da notificação
  /// [body] - Corpo/mensagem da notificação
  Future<void> sendNotification({
    required String title,
    required String body,
  });
}


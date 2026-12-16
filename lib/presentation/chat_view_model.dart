import 'package:flutter/foundation.dart';

import '../data/transcar_repository.dart';

class ChatViewModel extends ChangeNotifier {
  ChatViewModel(this.repository, this.role) : messages = repository.messages();

  final TranscarRepository repository;
  final String role;
  final Stream<List<Map<String, dynamic>>> messages;
  bool sending = false;
  bool _disposed = false;
  String? error;

  Future<bool> send(String text) async {
    if (text.trim().isEmpty || sending) return false;
    sending = true;
    error = null;
    notifyListeners();
    var sent = false;
    try {
      await repository.sendMessage(role, text.trim());
      sent = true;
    } catch (exception) {
      error = 'No se pudo enviar el mensaje: $exception';
    } finally {
      sending = false;
      if (!_disposed) notifyListeners();
    }
    return sent;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

import 'dart:async';

class BlockUserService {
  BlockUserService();

  /// Bloquea un usuario
  /// [userId] -> ID del usuario que se quiere bloquear
  Future<void> blockUser({
    required String userId,
  }) async {
    // Simulación de llamada a backend
    await Future.delayed(const Duration(seconds: 1));

    // TODO: reemplazar por la llamada real al API
    // Ejemplo:
    // final response = await http.post(
    //   Uri.parse('https://miapi.com/api/users/$userId/block'),
    //   headers: {'Content-Type': 'application/json'},
    // );
    //
    // if (response.statusCode != 200) {
    //   throw Exception('Error al bloquear usuario');
    // }

    print('Bloqueo simulado enviado: userId=$userId');
  }
}

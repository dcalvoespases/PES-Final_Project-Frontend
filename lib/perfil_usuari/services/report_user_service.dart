import 'dart:async';

class ReportUserService {
  ReportUserService();

  /// Envía un reporte de usuario
  /// [userId] -> ID del usuario que se reporta
  /// [reason] -> motivo del reporte (ej. enum.apiValue)
  /// [description] -> descripción opcional
  Future<void> reportUser({
    required String userId,
    required String reason,
    String? description,
  }) async {
    // Simulación de llamada a backend
    await Future.delayed(const Duration(seconds: 1));

    // TODO: reemplazar por la llamada real al API
    // Ejemplo:
    // final response = await http.post(
    //   Uri.parse('https://miapi.com/api/users/$userId/report'),
    //   headers: {'Content-Type': 'application/json'},
    //   body: jsonEncode({
    //     'reason': reason,
    //     'description': description ?? '',
    //   }),
    // );
    //
    // if (response.statusCode != 200) {
    //   throw Exception('Error al enviar reporte');
    // }

    print('Reporte simulado enviado: userId=$userId, reason=$reason, description=$description');
  }
}

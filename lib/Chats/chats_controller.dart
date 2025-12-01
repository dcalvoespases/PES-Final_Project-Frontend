import 'dart:convert';
import 'package:http/http.dart' as http;

class ChatsListController {
  final String baseUrl;

  ChatsListController({required this.baseUrl});

  Future<List<Map<String, dynamic>>> getUserChats() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/chats'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);

        return data.map((chat) {
          return {
            'id': chat['chat_id'],
            'name':
                "${chat['other_user']['name']} ${chat['other_user']['surname']}",
            'lastMessage': chat['last_message']?['content'] ?? '',
            'image': chat['other_user']['profile_picture'] ?? '',
          };
        }).toList();
      } else {
        throw Exception("Error del backend: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error al obtener chats: $e");
    }
  }
}

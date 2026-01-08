import 'dart:convert';
import 'package:http/http.dart' as http;
import '../entities/user.dart';
import '../../../session_manager.dart';
import '../../../features/authentication/data/datasources/auth_local_data_source.dart';
import '../../../core/di/injection_container.dart' as di;

class UserService {
  final String baseUrl;

  UserService(this.baseUrl);

  Future<User> getPublicUserById(String userId) async {
    // Intentar primero con /api/users/:userId
    var url = Uri.parse('$baseUrl/api/users/$userId');
    print('DEBUG [UserService]: Fetching user info for $userId from $url');
    print('DEBUG [UserService]: userId might be username or ID, backend will handle lookup');

    // Intentar obtener token de SessionManager, con fallback a AuthLocalDataSource
    var token = await SessionManager.getToken();
    if (token == null) {
      print('DEBUG [UserService]: Token not in SessionManager, checking AuthLocalDataSource...');
      try {
        final authLocal = di.sl<AuthLocalDataSource>();
        final tokenModel = await authLocal.getCachedToken();
        if (tokenModel != null) {
          token = tokenModel.token;
          print('DEBUG [UserService]: Token recovered from AuthLocalDataSource, syncing to SessionManager');
          await SessionManager.saveToken(token);
        }
      } catch (e) {
        print('DEBUG [UserService]: Error retrieving token from AuthLocalDataSource: $e');
      }
    }

    var response = await SessionManager.getWithAuth(url.toString());

    print('DEBUG [UserService]: Response status: ${response.statusCode}');
    print('DEBUG [UserService]: Response body: ${response.body}');

    // Si falla con 404, el backend podría estar buscando por username
    // En ese caso, retornar un usuario vacío para no romper la interfaz
    if (response.statusCode == 404) {
      print('DEBUG [UserService]: User not found with /api/users/:userId, trying fallback');
      // Crear un User vacío con el userId como nombre
      return User(
        uid: userId,
        name: userId,
        surname: '',
        username: userId,
        profilePicture: null,
        valorationsScore: 0.0,
      );
    }

    if (response.statusCode != 200) {
      throw Exception('Error HTTP ${response.statusCode}');
    }

    final Map<String, dynamic> jsonBody = jsonDecode(response.body);

    if (jsonBody['success'] != true) {
      print('DEBUG [UserService]: Success is false, message: ${jsonBody['message']}');
      throw Exception(jsonBody['message'] ?? 'Error en la respuesta del servidor');
    }

    final data = jsonBody['data'];
    print('DEBUG [UserService]: Data received: $data');
    print('DEBUG [UserService]: Checking for user_id in data...');
    print('DEBUG [UserService]:   data["user_id"] = ${data['user_id']}');
    print('DEBUG [UserService]:   data["uid"] = ${data['uid']}');

    // Extraer datos de registered_user si existen
    final registeredUser = data['registered_user'] ?? data;
    print('DEBUG [UserService]: Registered user data: $registeredUser');
    print('DEBUG [UserService]:   registeredUser["user_id"] = ${registeredUser['user_id']}');

    final user = User(
      uid: data['user_id'] ?? registeredUser['user_id'] ?? data['uid'] ?? userId,
      name: registeredUser['name'] ?? '',
      surname: registeredUser['surname'] ?? '',
      username: registeredUser['username'] ?? '',
      profilePicture: registeredUser['profile_picture'],
      valorationsScore: (data['valorations_score'] ?? registeredUser['valorations_score'] ?? 0).toDouble(),
    );

    print('DEBUG [UserService]: Created user object: uid=${user.uid}, name=${user.name}, surname=${user.surname}');
    return user;
  }

  /// Busca el user_id real a partir del author (username)
  Future<String?> getUserIdByUsername(String username) async {
    try {
      final url = Uri.parse('$baseUrl/api/publications/trades');
      print('DEBUG [UserService]: Searching for user_id of username "$username" in trades list');

      final response = await SessionManager.getWithAuth(url.toString());

      if (response.statusCode != 200) {
        print('DEBUG [UserService]: Failed to fetch trades list: ${response.statusCode}');
        return null;
      }

      final jsonBody = jsonDecode(response.body);
      final List data = jsonBody['data'] ?? [];

      // Buscar el primer trade del usuario y extraer su user_id
      for (var trade in data) {
        if (trade['author'] == username && trade['user_id'] != null) {
          print('DEBUG [UserService]: Found user_id for "$username": ${trade['user_id']}');
          return trade['user_id'].toString();
        }
      }

      print('DEBUG [UserService]: user_id not found for username "$username"');
      return null;
    } catch (e) {
      print('DEBUG [UserService]: Error searching for user_id: $e');
      return null;
    }
  }

  /// Obtiene información del usuario desde los datos de sus trades/productos
  Future<User> getUserFromTrades(String userIdentifier) async {
    // Intentar primero con el identificador directo (por si es un ID real)
    var url = Uri.parse('$baseUrl/api/publications/trades/user/$userIdentifier');
    print('DEBUG [UserService]: Fetching user info from trades for "$userIdentifier" from $url');

    var response = await SessionManager.getWithAuth(url.toString());
    print('DEBUG [UserService]: Trades response status: ${response.statusCode}');

    // Si falla o retorna data vacía, intentar obtener el user_id real del username
    var jsonBody = response.statusCode == 200 ? jsonDecode(response.body) : null;
    var data = jsonBody != null ? (jsonBody['data'] ?? []) as List : [];
    
    if (response.statusCode != 200 || data.isEmpty) {
      print('DEBUG [UserService]: Direct user lookup failed or empty (status: ${response.statusCode}, items: ${data.length}), trying to get real user_id');
      final realUserId = await getUserIdByUsername(userIdentifier);
      if (realUserId != null && realUserId != userIdentifier) {
        print('DEBUG [UserService]: Got real user_id: $realUserId, retrying');
        url = Uri.parse('$baseUrl/api/publications/trades/user/$realUserId');
        response = await SessionManager.getWithAuth(url.toString());
        print('DEBUG [UserService]: Retry response status: ${response.statusCode}');
        
        if (response.statusCode == 200) {
          jsonBody = jsonDecode(response.body);
          data = jsonBody['data'] ?? [];
        }
      }
    }

    if (response.statusCode != 200) {
      throw Exception('Error al obtener datos del usuario desde trades');
    }

    if (data.isEmpty) {
      print('DEBUG [UserService]: No trades found for user after all attempts, returning minimal profile');
      // Si no tiene trades, retornar perfil mínimo
      return User(
        uid: userIdentifier,
        name: userIdentifier,
        surname: '',
        username: userIdentifier,
        profilePicture: null,
        valorationsScore: 0.0,
      );
    }

    // Extraer información del usuario del primer trade
    final firstTrade = data[0];
    print('DEBUG [UserService]: Extracting user info from first trade: $firstTrade');

    // Intentar obtener información del usuario del trade
    final trader = firstTrade['trader'] ?? firstTrade['author'];
    final registeredUser = firstTrade['trader']?['registered_user'] ?? firstTrade['author']?['registered_user'];

    if (registeredUser != null) {
      final user = User(
        uid: registeredUser['user_id'] ?? registeredUser['uid'] ?? userIdentifier,
        name: registeredUser['name'] ?? userIdentifier,
        surname: registeredUser['surname'] ?? '',
        username: registeredUser['username'] ?? userIdentifier,
        profilePicture: registeredUser['profile_picture'],
        valorationsScore: (registeredUser['valorations_score'] ?? 0).toDouble(),
      );
      print('DEBUG [UserService]: User extracted from trades: ${user.name} ${user.surname}');
      return user;
    }

    // Fallback: retornar perfil mínimo
    return User(
      uid: userIdentifier,
      name: userIdentifier,
      surname: '',
      username: userIdentifier,
      profilePicture: null,
      valorationsScore: 0.0,
    );
  }
}
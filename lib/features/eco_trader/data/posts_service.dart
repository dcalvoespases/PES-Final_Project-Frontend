import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../../../../core/di/injection_container.dart' as di;
import '../../../../session_manager.dart';
import '../../authentication/data/datasources/auth_local_data_source.dart';
import '../domain/entities/product.dart';

class PostsService {
  PostsService();

  String _apiHost() {
    final ip = SessionManager.apiIP ?? '127.0.0.1';
    return 'http://$ip:3001';
  }

  String _baseUrl() {
    return '${_apiHost()}/api';
  }

  /// Resuelve URLs de imagen relativas a absolutas
  String _resolveImageUrl(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '';
    final value = raw.trim();
    
    // Si ya es una URL absoluta (http/https), devolverla tal cual
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }
    
    // Si comienza con //, agregarle el protocolo
    if (value.startsWith('//')) {
      return 'http:$value';
    }
    
    // Si es una ruta relativa, construir URL completa con el host del API
    final host = _apiHost();
    if (value.startsWith('/')) {
      return '$host$value';
    }
    
    return '$host/$value';
  }

  int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse('$value') ?? 0;
  }

  String _pickFirstString(Map<String, dynamic> map, List<String> keys) {
    for (final key in keys) {
      final val = map[key];
      if (val == null) continue;
      final str = '$val'.trim();
      if (str.isNotEmpty) return str;
    }
    return '';
  }

  Product _mapItemToProduct(dynamic item) {
    final map = item is Map<String, dynamic>
        ? item
        : (item is Map ? Map<String, dynamic>.from(item) : <String, dynamic>{});

    final id = _pickFirstString(map, ['id', 'publication_id', '_id']);
    final title = _pickFirstString(map, ['title', 'name']);
    final description = _pickFirstString(map, ['description', 'desc']);

    final pubMedia = map['publication_media'];
    String imageUrl = '';
    if (pubMedia is List && pubMedia.isNotEmpty) {
      imageUrl = pubMedia.first['media_url']?.toString() ?? '';
    }
    if (imageUrl.isEmpty) {
      imageUrl = _pickFirstString(map, ['image', 'imageUrl', 'picture', 'media_url']);
    }

    final trade = map['trade'] is Map ? Map<String, dynamic>.from(map['trade'] as Map) : null;

    final ecoPoints = _parseInt(trade?['points_price']) != 0
        ? _parseInt(trade!['points_price'])
        : (_parseInt(map['price']) != 0 ? _parseInt(map['price']) : _parseInt(map['ecoPoints']));

    final traderId = _pickFirstString(map, ['author', 'traderId', 'userId', 'client_id']);
    final tradeId = trade != null ? _pickFirstString(trade, ['trade_id', '_id', 'id']) : null;
    final finalImageUrl = imageUrl.isNotEmpty ? _resolveImageUrl(imageUrl) : 'assets/images/ecomap_logo.png';

    return Product(
      id: id,
      title: title,
      description: description,
      imageUrl: finalImageUrl,
      ecoPoints: ecoPoints,
      traderId: traderId,
      tradeId: tradeId,
    );
  }

  Future<List<Product>> fetchPosts() async {
    // Según swagger.yaml las publicaciones (trades) están en /api/publications/trades
    final url = '${_baseUrl()}/publications/trades';

    // Obtener token (requerido según swagger)
    var token = await SessionManager.getToken();
    if (token == null) {
      try {
        const storage = FlutterSecureStorage();
        final t = await storage.read(key: 'jwt_token');
        if (t != null) {
          token = t;
          await SessionManager.saveToken(t);
        }
      } catch (e) {
        // ignore
      }
    }

    if (token != null) {
      try {
        print('PostsService.fetchPosts - token preview: ${token.length>10 ? '${token.substring(0,10)}...' : token}');
      } catch (_) {}

      final authResponse = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('PostsService.fetchPosts - GET (auth) $url -> ${authResponse.statusCode}');
      print('PostsService.fetchPosts - body: ${authResponse.body}');

      if (authResponse.statusCode == 200) {
        final body = jsonDecode(authResponse.body);

        List items = [];

        if (body is List) {
          items = List.from(body);
        } else if (body is Map) {
          if (body['data'] != null) {
            final d = body['data'];
            if (d is List) {
              items = List.from(d);
            } else if (d is Map && d['docs'] != null) items = List.from(d['docs']);
          } else if (body['posts'] != null) {
            items = List.from(body['posts']);
          } else if (body['docs'] != null) {
            items = List.from(body['docs']);
          } else if (body['result'] != null) {
            final r = body['result'];
            if (r is List) items = List.from(r);
          }
        }

        if (items.isEmpty) {
          try {
            final alt = jsonDecode(authResponse.body);
            if (alt is List) items = List.from(alt);
          } catch (_) {}
        }

        return items.map<Product>(_mapItemToProduct).toList();
      }
      // if authResponse not 200 continue to try unauthenticated
      if (authResponse.statusCode == 401 || authResponse.statusCode == 403) {
        print('PostsService.fetchPosts - auth failed (${authResponse.statusCode}), trying unauthenticated GET');
      }
    }

    // If there's still no token, try to read cached token via AuthLocalDataSource (DI)
    if (token == null) {
      try {
        print('PostsService.fetchPosts - SessionManager.isLoggedIn=${SessionManager.isLoggedIn}');
        final authLocal = di.sl<AuthLocalDataSource>();
        final tokenModel = await authLocal.getCachedToken();
        if (tokenModel != null) {
          token = tokenModel.token;
          print('PostsService.fetchPosts - got token from AuthLocalDataSource (cache)');
          await SessionManager.saveToken(token);

          // Now that we have a token, try authenticated GET immediately
          try {
            print('PostsService.fetchPosts - trying authenticated GET after cache retrieval');
            final authResponse2 = await http.get(
              Uri.parse(url),
              headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer $token',
              },
            );
            print('PostsService.fetchPosts - GET (auth2) $url -> ${authResponse2.statusCode}');
            print('PostsService.fetchPosts - body: ${authResponse2.body}');
            if (authResponse2.statusCode == 200) {
              final body = jsonDecode(authResponse2.body);
              List items = [];
              if (body is List) {
                items = List.from(body);
              } else if (body is Map) {
                if (body['data'] != null) {
                  final d = body['data'];
                  if (d is List) {
                    items = List.from(d);
                  } else if (d is Map && d['docs'] != null) items = List.from(d['docs']);
                } else if (body['posts'] != null) {
                  items = List.from(body['posts']);
                } else if (body['docs'] != null) {
                  items = List.from(body['docs']);
                } else if (body['result'] != null) {
                  final r = body['result'];
                  if (r is List) items = List.from(r);
                }
              }

              if (items.isEmpty) {
                try {
                  final alt = jsonDecode(authResponse2.body);
                  if (alt is List) items = List.from(alt);
                } catch (_) {}
              }

              return items.map<Product>(_mapItemToProduct).toList();
            }
          } catch (e) {
            print('PostsService.fetchPosts - error on auth2 GET: $e');
          }
        } else {
          print('PostsService.fetchPosts - no token in AuthLocalDataSource cache');
        }
      } catch (e) {
        print('PostsService.fetchPosts - error reading AuthLocalDataSource: $e');
      }
    }

    // Try unauthenticated GET as fallback (some deployments allow public GET)
    final response = await http.get(Uri.parse(url), headers: {'Content-Type': 'application/json'});
    print('PostsService.fetchPosts - GET (unauth) $url -> ${response.statusCode}');
    print('PostsService.fetchPosts - body: ${response.body}');

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);

      List items = [];

      if (body is List) {
        items = List.from(body);
      } else if (body is Map) {
        if (body['data'] != null) {
          final d = body['data'];
          if (d is List) {
            items = List.from(d);
          } else if (d is Map && d['docs'] != null) items = List.from(d['docs']);
        } else if (body['posts'] != null) {
          items = List.from(body['posts']);
        } else if (body['docs'] != null) {
          items = List.from(body['docs']);
        } else if (body['result'] != null) {
          final r = body['result'];
          if (r is List) items = List.from(r);
        }
      }

      if (items.isEmpty) {
        try {
          final alt = jsonDecode(response.body);
          if (alt is List) items = List.from(alt);
        } catch (_) {}
      }

      return items.map<Product>(_mapItemToProduct).toList();
    } else {
      if (response.statusCode == 401 || response.statusCode == 403) {
        throw Exception('Acceso denegado al obtener publicaciones: ${response.statusCode}. Token inválido o expirado.');
      }
      throw Exception('Error fetching posts: ${response.statusCode} ${response.body}');
    }
  }

  Future<Product> createPost({
    required String title,
    required String description,
    File? imageFile,
    String? imageUrl,
    required int ecoPoints,
  }) async {
    final url = '${_baseUrl()}/publications/trades';

    // Ensure token is available for SessionManager.postWithAuth
    var token = await SessionManager.getToken();
    if (token == null) {
      // Try to read directly from secure storage (fallback)
      try {
        const storage = FlutterSecureStorage();
        final t = await storage.read(key: 'jwt_token');
        if (t != null) {
          await SessionManager.saveToken(t);
          token = t;
        }
      } catch (e) {
        // ignore fallback errors, will throw below if still null
      }
    }

    if (token == null) {
      throw Exception('No hay token de autenticación');
    }

    try {
      print('PostsService.createPost - token preview: ${token.length>10 ? '${token.substring(0,10)}...' : token}');
    } catch (_) {}

    // Crear MultipartRequest en lugar de JSON
    final request = http.MultipartRequest('POST', Uri.parse(url));

    // Añadir headers de autenticación
    request.headers['Authorization'] = 'Bearer $token';

    // Añadir los campos que el backend espera
    request.fields['title'] = title;
    request.fields['description'] = description;
    request.fields['itemState'] = 'New';
    request.fields['price'] = ecoPoints.toString();
    request.fields['pointsPrice'] = ecoPoints.toString();

    // Añadir archivo de imagen si existe
    if (imageFile != null) {
      try {
        print('📸 Procesando imagen del archivo: ${imageFile.path}');

        // Verificar que el archivo existe
        if (!imageFile.existsSync()) {
          print('⚠️ El archivo no existe: ${imageFile.path}');
        } else {
          // Obtener nombre del archivo
          final fileName = imageFile.path
              .split(Platform.isWindows ? '\\' : '/')
              .last;
          final ext = fileName.split('.').last.toLowerCase();

          print('📄 Nombre del archivo: $fileName');
          print('📝 Extensión: $ext');

          // Leer y validar magic bytes
          final bytes = await imageFile.readAsBytes();
          print('📦 Tamaño del archivo: ${bytes.length} bytes');

          if (bytes.length < 4) {
            throw Exception('Archivo demasiado pequeño');
          }

          // Validar que sea JPEG o PNG y determinar MediaType
          bool isJpeg =
              (bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF);
          bool isPng =
              (bytes[0] == 0x89 &&
              bytes[1] == 0x50 &&
              bytes[2] == 0x4E &&
              bytes[3] == 0x47);

          if (!isJpeg && !isPng) {
            throw Exception(
              'Formato no válido. Magic bytes: ${bytes.take(4).map((b) => b.toRadixString(16)).join(' ')}',
            );
          }

          // Determinar contentType basado en magic bytes
          MediaType contentType;
          if (isJpeg) {
            contentType = MediaType('image', 'jpeg');
            print('✅ Validación: JPEG válido');
          } else {
            contentType = MediaType('image', 'png');
            print('✅ Validación: PNG válido');
          }

          // Usar fromBytes en lugar de fromPath (más compatible con algunos backends)
          final multipartFile = http.MultipartFile.fromBytes(
            'image',
            bytes,
            filename: fileName,
            contentType: contentType,
          );

          request.files.add(multipartFile);
          print(
            '✅ Imagen agregada con fromBytes. Content-Type: ${contentType.mimeType}',
          );
        }
      } catch (e) {
        print('❌ Error procesando imagen para multipart: $e');
        rethrow; // Relanzar el error para que sea visible
      }
    } else {
      print('⚠️ No se proporcionó archivo de imagen');

      // Advertencia: Si no hay archivo pero sí hay imageUrl, ignorar (no se usa en multipart)
      if (imageUrl != null && imageUrl.isNotEmpty) {
        print('⚠️ imageUrl ignorado en MultipartRequest: $imageUrl');
      }
    }

    print('📤 MultipartRequest a enviar:');
    print('   URL: $url');
    print('   Headers: ${request.headers}');
    print('   title: $title');
    print('   description: $description');
    print('   itemState: New');
    print('   pointsPrice: $ecoPoints');
    print('   archivos: ${request.files.length}');
    print('   campos: ${request.fields.length}');
    print('   Todos los campos: ${request.fields}');
    if (request.files.isNotEmpty) {
      for (int i = 0; i < request.files.length; i++) {
        final file = request.files[i];
        print(
          '     📁 Archivo $i: campo="${file.field}", filename="${file.filename}", size=${file.length}, contentType=${file.contentType}',
        );
      }
    }

    // Enviar la request
    try {
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('📥 Respuesta del backend: ${response.statusCode}');
      print('📥 Body de respuesta: ${response.body}');
      print('📥 Headers de respuesta: ${response.headers}');

      if (request.files.isNotEmpty) {
        for (int i = 0; i < request.files.length; i++) {
          final file = request.files[i];
          print(
            '     📁 Archivo $i: campo="${file.field}", filename="${file.filename}", size=${file.length}',
          );
        }
      }

      if (response.statusCode == 201 || response.statusCode == 200) {
        print(
          '✅ PostsService.createPost - Respuesta exitosa: ${response.body}',
        );
        final data = jsonDecode(response.body);
        print('📦 PostsService.createPost - Data parseada: $data');
        final item = data is Map && data['data'] != null ? data['data'] : data;
        print('📦 PostsService.createPost - Item extraído: $item');

        final id = item['_id'] ?? item['id'] ?? '';
        final titleR = item['title'] ?? '';
        final descriptionR = item['description'] ?? '';

        // Buscar la URL de imagen en publication_media
        String imageUrlR = '';
        if (item is Map) {
          if (item['publication_media'] != null) {
            if (item['publication_media'] is Map) {
              imageUrlR = item['publication_media']['media_url'] ?? '';
            } else if (item['publication_media'] is List &&
                item['publication_media'].isNotEmpty) {
              imageUrlR = item['publication_media'][0]['media_url'] ?? '';
            }
          }
          if (imageUrlR.isEmpty) {
            imageUrlR =
                item['imageUrl'] ??
                item['image'] ??
                item['media_url'] ??
                item['picture'] ??
                '';
          }
        }
        print(
          '🖼️ PostsService.createPost - ImageURL recibida del backend: $imageUrlR',
        );

        final resolvedImageUrl = _resolveImageUrl(imageUrlR);
        print('🔗 PostsService.createPost - ImageURL resuelta: $resolvedImageUrl');

        final ecoPointsR = item['ecoPoints'] is int
            ? item['ecoPoints']
            : (int.tryParse('${item['ecoPoints']}') ?? 0);
        final traderId =
            item['userId'] ?? item['traderId'] ?? item['client_id'] ?? '';

        return Product(
          id: id.toString(),
          title: titleR.toString(),
          description: descriptionR.toString(),
          imageUrl: resolvedImageUrl.isNotEmpty
              ? resolvedImageUrl
              : 'assets/images/ecomap_logo.png',
          ecoPoints: ecoPointsR,
          traderId: traderId.toString(),
        );
      } else {
        print('❌ Error en respuesta del backend: ${response.statusCode}');
        print('❌ Body: ${response.body}');
        throw Exception(
          'Error creating post: ${response.statusCode} ${response.body}',
        );
      }
    } catch (e) {
      print('❌ Exception durante envío de MultipartRequest: $e');
      rethrow;
    }
  }

  /// Actualizar una publicación existente. Requiere autenticación.
  /// Similar a createPost pero actualiza un producto existente.
  /// Endpoint: PATCH /api/publications/trades/{id}/body
  Future<Product> updatePost({
    required String publicationId,
    required String title,
    required String description,
    File? imageFile,
    String? imageUrl,
    required int ecoPoints,
    String? tradeId,
  }) async {
    // El endpoint correcto según el backend es: PATCH /api/publications/trades/:id/body
    final url = '${_baseUrl()}/publications/trades/$publicationId/body';

    // Asegurar que el token esté disponible
    var token = await SessionManager.getToken();
    if (token == null) {
      try {
        const storage = FlutterSecureStorage();
        final t = await storage.read(key: 'jwt_token');
        if (t != null) {
          await SessionManager.saveToken(t);
          token = t;
        }
      } catch (e) {
        // ignore fallback errors
      }
    }

    if (token == null) {
      throw Exception('No hay token de autenticación');
    }

    try {
      print('PostsService.updatePost - token preview: ${token.length>10 ? '${token.substring(0,10)}...' : token}');
    } catch (_) {}

    try {
      print('PostsService.updatePost - trying PATCH $url');
      
      // Crear MultipartRequest para actualización
      final request = http.MultipartRequest('PATCH', Uri.parse(url));

      // Añadir headers de autenticación
      request.headers['Authorization'] = 'Bearer $token';

      // Añadir campos de actualización
      request.fields['title'] = title;
      request.fields['description'] = description;
      request.fields['price'] = ecoPoints.toString();
      request.fields['pointsPrice'] = ecoPoints.toString();

      // Añadir archivo de imagen si existe
      if (imageFile != null) {
        try {
          print('📸 Procesando imagen del archivo: ${imageFile.path}');

          if (!imageFile.existsSync()) {
            print('⚠️ El archivo no existe: ${imageFile.path}');
          } else {
            final fileName = imageFile.path
                .split(Platform.isWindows ? '\\' : '/')
                .last;

            final bytes = await imageFile.readAsBytes();
            print('📦 Tamaño del archivo: ${bytes.length} bytes');

            if (bytes.length < 4) {
              throw Exception('Archivo demasiado pequeño');
            }

            bool isJpeg =
                (bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF);
            bool isPng =
                (bytes[0] == 0x89 &&
                bytes[1] == 0x50 &&
                bytes[2] == 0x4E &&
                bytes[3] == 0x47);

            if (!isJpeg && !isPng) {
              throw Exception(
                'Formato no válido. Magic bytes: ${bytes.take(4).map((b) => b.toRadixString(16)).join(' ')}',
              );
            }

            MediaType contentType;
            if (isJpeg) {
              contentType = MediaType('image', 'jpeg');
              print('✅ Validación: JPEG válido');
            } else {
              contentType = MediaType('image', 'png');
              print('✅ Validación: PNG válido');
            }

            final multipartFile = http.MultipartFile.fromBytes(
              'image',
              bytes,
              filename: fileName,
              contentType: contentType,
            );

            request.files.add(multipartFile);
            print(
              '✅ Imagen agregada con fromBytes. Content-Type: ${contentType.mimeType}',
            );
          }
        } catch (e) {
          print('❌ Error procesando imagen para multipart: $e');
          // No lanzar error, continuar sin imagen
        }
      } else {
        print('⚠️ No se proporcionó archivo de imagen para actualización');
      }

      print('📤 MultipartRequest PATCH a enviar:');
      print('   URL: $url');
      print('   Campos: ${request.fields}');
      print('   Archivos: ${request.files.length}');

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('📥 Respuesta del backend (PATCH): ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ PostsService.updatePost - Respuesta exitosa: ${response.body}');
        final data = jsonDecode(response.body);
        final item = data is Map && data['data'] != null ? data['data'] : data;

        final id = item['_id'] ?? item['id'] ?? publicationId;
        final titleR = item['title'] ?? title;
        final descriptionR = item['description'] ?? description;

        String imageUrlR = '';
        if (item is Map) {
          if (item['publication_media'] != null) {
            if (item['publication_media'] is Map) {
              imageUrlR = item['publication_media']['media_url'] ?? '';
            } else if (item['publication_media'] is List &&
                item['publication_media'].isNotEmpty) {
              imageUrlR = item['publication_media'][0]['media_url'] ?? '';
            }
          }
          if (imageUrlR.isEmpty) {
            imageUrlR =
                item['imageUrl'] ??
                item['image'] ??
                item['media_url'] ??
                item['picture'] ??
                '';
          }
        }

        final resolvedImageUrl = _resolveImageUrl(imageUrlR);

        final ecoPointsR = item['ecoPoints'] is int
            ? item['ecoPoints']
            : (int.tryParse('${item['ecoPoints']}') ?? ecoPoints);
        final traderId =
            item['userId'] ?? item['traderId'] ?? item['client_id'] ?? '';

        return Product(
          id: id.toString(),
          title: titleR.toString(),
          description: descriptionR.toString(),
          imageUrl: resolvedImageUrl.isNotEmpty
              ? resolvedImageUrl
              : 'assets/images/ecomap_logo.png',
          ecoPoints: ecoPointsR,
          traderId: traderId.toString(),
          tradeId: tradeId,
        );
      } else {
        print('❌ Error en respuesta del backend (PATCH): ${response.statusCode}');
        print('❌ Body: ${response.body}');
        throw Exception(
          'Error updating post: ${response.statusCode} ${response.body}',
        );
      }
    } catch (e) {
      print('❌ Exception durante envío de MultipartRequest (PATCH): $e');
      rethrow;
    }
  }

  /// Eliminar una publicación por id. Requiere autenticación.
  /// Eliminar una publicación. Se intenta primero por `tradeId` (si se pasa),
  /// luego por `publicationId`.
  Future<bool> deletePost({
    required String publicationId,
    String? tradeId,
  }) async {
    // Prioritize the publicationId (swagger defines DELETE /api/publications/{id})
    final List<String> idCandidates = [];
    if (publicationId.isNotEmpty) idCandidates.add(publicationId);
    if (tradeId != null && tradeId.isNotEmpty) idCandidates.add(tradeId);

    Exception? lastError;

    // For each id candidate try several plausible endpoint patterns.
    for (final id in idCandidates) {
      // Order of attempted paths: prefer the swagger-defined publication delete,
      // then try other plausible variants if backend uses different routing.
      final urlPaths = <String>[
        '/publications/$id',
        '/publications/trades/$id',
        '/publications/trade/$id',
        '/trades/$id',
        '/trades/publications/$id',
        '/publication/trades/$id',
        '/publication/$id',
        // try as query param in case the API expects it
        '/publications?id=$id',
        '/publications/trades?id=$id',
      ];

      for (final path in urlPaths) {
        final url = '${_baseUrl()}$path';
        try {
          print('PostsService.deletePost - trying DELETE $url');
          final response = await SessionManager.deleteWithAuth(url);
          print('PostsService.deletePost - response: ${response.statusCode} ${response.body}');
          if (response.statusCode == 200 || response.statusCode == 204) {
            return true;
          }
          // Save last error and try next candidate
          lastError = Exception('Error deleting post: ${response.statusCode} ${response.body}');
          // if 404 continue to try next candidate
          if (response.statusCode == 404) continue;
          // for other codes throw immediately
          throw lastError;
        } catch (e) {
          lastError = e is Exception ? e : Exception(e.toString());
          // try next endpoint pattern
        }
      }
    }

    if (lastError != null) throw lastError;
    return false;
  }
}

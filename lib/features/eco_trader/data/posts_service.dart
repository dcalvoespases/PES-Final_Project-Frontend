import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../../../../core/di/injection_container.dart' as di;
import '../../../../session_manager.dart';
import '../../authentication/data/datasources/auth_local_data_source.dart';
import '../domain/entities/product.dart';

class PostsService {
  PostsService();

  String _baseUrl() {
    final ip = SessionManager.apiIP ?? '127.0.0.1';
    return 'http://$ip:3001/api';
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

        return items.map<Product>((item) {
          // 🔍 DEBUG: Imprimir item completo para inspección
          print('📦 PostsService.fetchPosts - Item recibido: $item');
          
          final id = item is Map ? (item['_id'] ?? item['publication_id'] ?? item['id'] ?? item['uuid'] ?? '') : '';
          final title = item is Map ? (item['title'] ?? item['name'] ?? '') : '';
          final description = item is Map ? (item['description'] ?? item['desc'] ?? '') : '';
          String imageUrl = '';
          try {
            if (item is Map && item['publication_media'] != null) {
              // Verificar si publication_media es un objeto (Map) o una lista
              if (item['publication_media'] is Map) {
                imageUrl = item['publication_media']['media_url'] ?? '';
                print('🖼️ Imagen desde publication_media (Map): $imageUrl');
              } else if (item['publication_media'] is List && item['publication_media'].isNotEmpty) {
                imageUrl = item['publication_media'][0]['media_url'] ?? '';
                print('🖼️ Imagen desde publication_media (List): $imageUrl');
              }
            }
          } catch (e) {
            print('⚠️ Error al obtener publication_media: $e');
          }
          if (imageUrl.isEmpty) {
            imageUrl = item is Map ? (item['imageUrl'] ?? item['image'] ?? item['picture'] ?? item['media_url'] ?? '') : '';
            if (imageUrl.isNotEmpty) {
              print('🖼️ Imagen desde campos alternativos: $imageUrl');
            }
          }
          final ecoPoints = (item is Map && item['trade'] != null)
              ? (item['trade']['points_price'] is int ? item['trade']['points_price'] : (int.tryParse('${item['trade']['points_price']}') ?? 0))
              : ((item is Map && item['ecoPoints'] != null) ? (item['ecoPoints'] is int ? item['ecoPoints'] : (int.tryParse('${item['ecoPoints']}') ?? 0)) : 0);
          final traderId = item is Map ? (item['client_id'] ?? item['institution_id'] ?? item['userId'] ?? item['traderId'] ?? item['author'] ?? '') : '';
          String? tradeId;
          try {
            if (item is Map && item['trade'] is Map) {
              final t = item['trade'] as Map;
              tradeId = (t['trade_id'] ?? t['_id'] ?? t['id'] ?? t['uuid'])?.toString();
            }
          } catch (_) {}

          final finalImageUrl = imageUrl.toString().isNotEmpty ? imageUrl.toString() : 'assets/images/ecomap_logo.png';
          print('✅ Producto: $title | ImageURL final: $finalImageUrl');

            return Product(
              id: id.toString(),
              title: title.toString(),
              description: description.toString(),
              imageUrl: finalImageUrl,
              ecoPoints: ecoPoints,
              traderId: traderId.toString(),
              tradeId: tradeId,
            );
        }).toList();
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

              return items.map<Product>((item) {
                final id = item is Map ? (item['_id'] ?? item['publication_id'] ?? item['id'] ?? item['uuid'] ?? '') : '';
                final title = item is Map ? (item['title'] ?? item['name'] ?? '') : '';
                final description = item is Map ? (item['description'] ?? item['desc'] ?? '') : '';
                String imageUrl = ''; 
                try {
                  if (item is Map && item['publication_media'] is List && item['publication_media'].isNotEmpty) {
                    imageUrl = item['publication_media'][0]['media_url'] ?? '';
                  }
                } catch (_) {}
                if (imageUrl.isEmpty) imageUrl = item is Map ? (item['imageUrl'] ?? item['image'] ?? item['picture'] ?? '') : '';
                final ecoPoints = (item is Map && item['trade'] != null)
                    ? (item['trade']['points_price'] is int ? item['trade']['points_price'] : (int.tryParse('${item['trade']['points_price']}') ?? 0))
                    : ((item is Map && item['ecoPoints'] != null) ? (item['ecoPoints'] is int ? item['ecoPoints'] : (int.tryParse('${item['ecoPoints']}') ?? 0)) : 0);
                final traderId = item is Map ? (item['client_id'] ?? item['institution_id'] ?? item['userId'] ?? item['traderId'] ?? item['author'] ?? '') : '';
                String? tradeId;
                try {
                  if (item is Map && item['trade'] is Map) {
                    final t = item['trade'] as Map;
                    tradeId = (t['trade_id'] ?? t['_id'] ?? t['id'] ?? t['uuid'])?.toString();
                  }
                } catch (_) {}

                  return Product(
                    id: id.toString(),
                    title: title.toString(),
                    description: description.toString(),
                    imageUrl: imageUrl.toString().isNotEmpty ? imageUrl.toString() : 'assets/images/ecomap_logo.png',
                    ecoPoints: ecoPoints,
                    traderId: traderId.toString(),
                    tradeId: tradeId,
                  );
              }).toList();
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

      return items.map<Product>((item) {
        final id = item is Map ? (item['_id'] ?? item['publication_id'] ?? item['id'] ?? item['uuid'] ?? '') : '';
        final title = item is Map ? (item['title'] ?? item['name'] ?? '') : '';
        final description = item is Map ? (item['description'] ?? item['desc'] ?? '') : '';
        String imageUrl = '';
        try {
          if (item is Map && item['publication_media'] is List && item['publication_media'].isNotEmpty) {
            imageUrl = item['publication_media'][0]['media_url'] ?? '';
          }
        } catch (_) {}
        if (imageUrl.isEmpty) imageUrl = item is Map ? (item['imageUrl'] ?? item['image'] ?? item['picture'] ?? '') : '';
        final ecoPoints = (item is Map && item['trade'] != null)
            ? (item['trade']['points_price'] is int ? item['trade']['points_price'] : (int.tryParse('${item['trade']['points_price']}') ?? 0))
            : ((item is Map && item['ecoPoints'] != null) ? (item['ecoPoints'] is int ? item['ecoPoints'] : (int.tryParse('${item['ecoPoints']}') ?? 0)) : 0);
        final traderId = item is Map ? (item['client_id'] ?? item['institution_id'] ?? item['userId'] ?? item['traderId'] ?? item['author'] ?? '') : '';
        String? tradeId;
        try {
          if (item is Map && item['trade'] is Map) {
            final t = item['trade'] as Map;
            tradeId = (t['trade_id'] ?? t['_id'] ?? t['id'] ?? t['uuid'])?.toString();
          }
        } catch (_) {}

                return Product(
                  id: id.toString(),
                  title: title.toString(),
                  description: description.toString(),
                  imageUrl: imageUrl.toString().isNotEmpty ? imageUrl.toString() : 'assets/images/ecomap_logo.png',
                  ecoPoints: ecoPoints,
                  traderId: traderId.toString(),
                  tradeId: tradeId,
                );
      }).toList();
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

    // Si hay un archivo de imagen, convertirlo a base64
    String? mediaUrl = imageUrl;
    if (imageFile != null) {
      try {
        print('📸 Procesando imagen del archivo: ${imageFile.path}');
        final bytes = await imageFile.readAsBytes();
        print('📊 Tamaño de la imagen: ${bytes.length} bytes');
        final base64Image = base64Encode(bytes);
        print('📊 Tamaño en base64: ${base64Image.length} caracteres');
        
        // Determinar el tipo MIME basado en la extensión
        String mimeType = 'image/jpeg';
        final ext = imageFile.path.split('.').last.toLowerCase();
        if (ext == 'png') mimeType = 'image/png';
        else if (ext == 'jpg' || ext == 'jpeg') mimeType = 'image/jpeg';
        else if (ext == 'gif') mimeType = 'image/gif';
        else if (ext == 'webp') mimeType = 'image/webp';
        
        mediaUrl = 'data:$mimeType;base64,$base64Image';
        print('✅ Imagen convertida a base64 con MIME: $mimeType');
        print('📝 Preview de mediaUrl (primeros 100 chars): ${mediaUrl.substring(0, mediaUrl.length > 100 ? 100 : mediaUrl.length)}...');
      } catch (e) {
        print('❌ Error encoding image to base64: $e');
        // Si falla, usar la URL por defecto
      }
    }

    final payload = jsonEncode({
      'title': title,
      'description': description,
      'itemState': 'New',
      'pointsPrice': ecoPoints,
      if (mediaUrl != null && mediaUrl.isNotEmpty) 'mediaUrl': mediaUrl,
    });
    
    print('📤 Payload a enviar (sin mediaUrl para evitar spam):');
    print('   title: $title');
    print('   description: $description');
    print('   ecoPoints: $ecoPoints');
    print('   mediaUrl presente: ${mediaUrl != null && mediaUrl.isNotEmpty}');
    print('   Tamaño total del payload: ${payload.length} bytes');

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

    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: payload,
    );

    print('📥 Respuesta del backend: ${response.statusCode}');
    print('📥 Headers de respuesta: ${response.headers}');
    
    if (response.statusCode == 201 || response.statusCode == 200) {
      print('✅ PostsService.createPost - Respuesta exitosa: ${response.body}');
      final data = jsonDecode(response.body);
      print('📦 PostsService.createPost - Data parseada: $data');
      final item = data is Map && data['data'] != null ? data['data'] : data;
      print('📦 PostsService.createPost - Item extraído: $item');

      final id = item['_id'] ?? item['id'] ?? '';
      final titleR = item['title'] ?? '';
      final descriptionR = item['description'] ?? '';
      
      // Buscar la URL de imagen en múltiples lugares posibles
      String imageUrlR = '';
      if (item is Map) {
        if (item['publication_media'] != null) {
          // Verificar si es Map o List
          if (item['publication_media'] is Map) {
            imageUrlR = item['publication_media']['media_url'] ?? '';
          } else if (item['publication_media'] is List && item['publication_media'].isNotEmpty) {
            imageUrlR = item['publication_media'][0]['media_url'] ?? '';
          }
        }
        if (imageUrlR.isEmpty) {
          imageUrlR = item['imageUrl'] ?? item['image'] ?? item['media_url'] ?? item['picture'] ?? '';
        }
      }
      print('🖼️ PostsService.createPost - ImageURL recibida del backend: $imageUrlR');
      
      final ecoPointsR = item['ecoPoints'] is int ? item['ecoPoints'] : (int.tryParse('${item['ecoPoints']}') ?? 0);
      final traderId = item['userId'] ?? item['traderId'] ?? item['client_id'] ?? '';

      return Product(
        id: id.toString(),
        title: titleR.toString(),
        description: descriptionR.toString(),
        imageUrl: imageUrlR.toString().isNotEmpty ? imageUrlR.toString() : 'assets/images/ecomap_logo.png',
        ecoPoints: ecoPointsR,
        traderId: traderId.toString(),
      );
    } else {
      throw Exception('Error creating post: ${response.statusCode} ${response.body}');
    }
  }

  /// Eliminar una publicación por id. Requiere autenticación.
  /// Eliminar una publicación. Se intenta primero por `tradeId` (si se pasa),
  /// luego por `publicationId`.
  Future<bool> deletePost({required String publicationId, String? tradeId}) async {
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

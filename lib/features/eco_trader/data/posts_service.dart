import 'dart:convert';
import 'dart:io';
import 'dart:convert' as convert_lib show utf8;

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../../../../core/di/injection_container.dart' as di;
import '../../../../core/network/api_config.dart';
import '../../../../session_manager.dart';
import '../../authentication/data/datasources/auth_local_data_source.dart';
import '../domain/entities/product.dart';

class PostsService {
  PostsService();

  String _parseStatus(dynamic raw) {
    debugPrint('🔍 _parseStatus - Parseando estado desde JSON:');
    debugPrint('   Raw type: ${raw.runtimeType}');

    String status = 'pending';
    if (raw is Map) {
      debugPrint('   Campos disponibles: ${raw.keys.toList()}');
      debugPrint('   publication_state: ${raw['publication_state']}');
      debugPrint('   status: ${raw['status']}');
      debugPrint('   state: ${raw['state']}');
      debugPrint('   trade: ${raw['trade']}');
      if (raw['trade'] is Map) {
        final trade = raw['trade'] as Map;
        debugPrint('   trade.status: ${trade['status']}');
        debugPrint('   trade.state: ${trade['state']}');
      }

      final candidate =
          raw['publication_state'] ??
          raw['status'] ??
          raw['publication_status'] ??
          raw['state'] ??
          (raw['trade'] is Map ? raw['trade']['status'] : null);
      if (candidate != null) {
        // Normalizar a lowercase para validar
        status = candidate.toString().trim().toLowerCase();
        debugPrint(
          '   ✅ Candidato seleccionado: $candidate → normalizado: $status',
        );
      } else {
        debugPrint(
          '   ⚠️ No se encontró ningún campo de estado, usando default: $status',
        );
      }
    }

    // Validar y normalizar a lowercase
    const allowed = ['pending', 'completed', 'cancelled'];
    if (!allowed.contains(status)) {
      debugPrint('   ⚠️ Estado "$status" no válido, usando default: pending');
      return 'pending';
    }
    debugPrint('   ✅ Estado final: $status');
    return status;
  }

  String _parseItemState(dynamic raw) {
    String state = 'new';
    if (raw is Map) {
      debugPrint('🔍 _parseItemState - Analizando item_state:');
      debugPrint('   raw[item_state]: ${raw['item_state']}');
      debugPrint('   raw[itemState]: ${raw['itemState']}');
      debugPrint('   raw[state]: ${raw['state']}');
      if (raw['trade'] is Map) {
        debugPrint('   raw[trade][item_state]: ${raw['trade']['item_state']}');
      }

      // Primero intentar desde el objeto trade (estructura completa)
      final candidate =
          (raw['trade'] is Map ? raw['trade']['item_state'] : null) ??
          raw['item_state'] ??
          raw['itemState'];

      // Si no se encuentra en trade, verificar si 'state' es un item_state válido
      // (en respuestas simplificadas, 'state' contiene el item_state)
      if (candidate == null && raw['state'] != null) {
        final stateValue = raw['state'].toString().toLowerCase();
        const itemStates = [
          'new',
          'little_used',
          'widely_used',
          'bad_condition',
        ];
        if (itemStates.contains(stateValue)) {
          state = stateValue;
          debugPrint(
            '   ✅ Usando raw[state] como item_state: "${raw['state']}" → normalizado: "$state"',
          );
          return state;
        }
      }

      if (candidate != null) {
        state = candidate.toString().toLowerCase();
        debugPrint(
          '   ✅ Candidato seleccionado: "$candidate" → normalizado: "$state"',
        );
      } else {
        debugPrint('   ⚠️ No se encontró item_state, usando default: "$state"');
      }
    } else {
      debugPrint('   ⚠️ raw NO es Map, tipo: ${raw.runtimeType}');
    }
    const allowed = ['new', 'little_used', 'widely_used', 'bad_condition'];
    if (!allowed.contains(state)) {
      debugPrint(
        '   ❌ Estado "$state" no válido, valores permitidos: $allowed',
      );
      debugPrint('   Usando default: "new"');
      return 'new';
    }
    debugPrint('   ✅ Estado final validado: "$state"');
    return state;
  }

  String _normalizeTradeState(String state) {
    final lower = state.toLowerCase().trim();
    switch (lower) {
      case 'pending':
        return 'Pending';
      case 'completed':
        return 'Completed';
      case 'cancelled':
      case 'canceled':
        return 'Cancelled';
      default:
        return 'Pending';
    }
  }

  String _baseUrl() {
    return '${ApiConfig.baseUrl}/api';
  }

  List _extractItemsFromBody(dynamic body) {
    if (body is List) return List.from(body);
    if (body is Map) {
      if (body['data'] is List) return List.from(body['data']);
      if (body['data'] is Map && body['data']['docs'] is List) {
        return List.from(body['data']['docs']);
      }
      if (body['posts'] is List) return List.from(body['posts']);
      if (body['docs'] is List) return List.from(body['docs']);
      if (body['result'] is List) return List.from(body['result']);
    }
    return [];
  }

  Product _mapItemToProduct(dynamic item) {
    final id = item is Map
        ? (item['_id'] ??
              item['publication_id'] ??
              item['id'] ??
              item['uuid'] ??
              '')
        : '';
    final title = item is Map ? (item['title'] ?? item['name'] ?? '') : '';
    final description = item is Map
        ? (item['description'] ?? item['desc'] ?? '')
        : '';

    String imageUrl = '';
    try {
      if (item is Map && item['publication_media'] != null) {
        final media = item['publication_media'];
        if (media is Map) {
          imageUrl = media['media_url']?.toString() ?? '';
        } else if (media is List && media.isNotEmpty) {
          final first = media.first;
          if (first is Map) imageUrl = first['media_url']?.toString() ?? '';
        }
      }
    } catch (_) {}
    if (imageUrl.isEmpty && item is Map) {
      imageUrl = (item['imageUrl'] ??
            item['image'] ??
            item['picture'] ??
            item['media_url'] ??
            '')
          .toString();
    }

    int? price;
    if (item is Map) {
      final directPrice = item['price'];
      if (directPrice != null) {
        price = directPrice is int
            ? directPrice
            : int.tryParse('$directPrice');
      }

      if (price == null && item['trade'] is Map) {
        final tradePrice = (item['trade'] as Map)['points_price'];
        if (tradePrice != null) {
          price = tradePrice is int
              ? tradePrice
              : int.tryParse('$tradePrice');
        }
      }
    }

    String traderId = '';
    if (item is Map) {
      final author = item['author'];
      if (author is Map) {
        traderId = (author['user_id'] ??
                author['uid'] ??
                author['id'] ??
                author['_id'] ??
                '')
            .toString();
      } else if (author != null) {
        traderId = author.toString();
      }

      if (traderId.isEmpty) {
        traderId = (item['user_id'] ??
              item['client_id'] ??
              item['institution_id'] ??
              item['userId'] ??
              item['traderId'] ??
              '')
            .toString();
      }
    }

    String? tradeId;
    try {
      if (item is Map && item['trade'] is Map) {
        final t = item['trade'] as Map;
        tradeId = (t['trade_id'] ?? t['_id'] ?? t['id'] ?? t['uuid'])
            ?.toString();
      }
    } catch (_) {}

    final status = _parseStatus(item);
    final itemState = _parseItemState(item);
    final finalImageUrl = imageUrl.isNotEmpty ? imageUrl : null;

    return Product(
      id: id.toString(),
      title: title.toString(),
      description: description.toString(),
      imageUrl: finalImageUrl,
      price: price,
      traderId: traderId,
      tradeId: tradeId,
      status: status,
      itemState: itemState,
    );
  }

  Future<String?> _resolveUserIdFromTrades(String username) async {
    try {
      final url = '${_baseUrl()}/publications/trades';
      final response = await SessionManager.getWithAuth(url);
      if (response.statusCode != 200) return null;

      final decoded = jsonDecode(response.body);
      final List trades = _extractItemsFromBody(decoded);
      for (final trade in trades) {
        if (trade is! Map) continue;

        final author = trade['author'];
        String? authorName;
        if (author is Map) {
          authorName = author['username']?.toString();
        } else if (author != null) {
          authorName = author.toString();
        }

        if (authorName != null &&
            authorName.toLowerCase() == username.toLowerCase()) {
          final candidate = trade['user_id'] ??
              trade['author_id'] ??
              trade['traderId'] ??
              trade['userId'];
          if (candidate != null) return candidate.toString();
        }
      }
    } catch (e) {
      debugPrint('⚠️ PostsService._resolveUserIdFromTrades error: $e');
    }
    return null;
  }

  Future<List<Product>> _fetchUserTradesFromUrl(String url) async {
    try {
      final response = await SessionManager.getWithAuth(url);
      if (response.statusCode != 200) return [];

      final decoded = jsonDecode(response.body);
      final List items = _extractItemsFromBody(decoded);
      return items.map<Product>(_mapItemToProduct).toList();
    } catch (e) {
      debugPrint('⚠️ PostsService._fetchUserTradesFromUrl error: $e');
      return [];
    }
  }

  Future<List<Product>> fetchPostsByUser(String userIdentifier) async {
    final query = userIdentifier.trim();
    if (query.isEmpty) return [];

    final primaryUrl = '${_baseUrl()}/publications/trades/user/$query';
    final primary = await _fetchUserTradesFromUrl(primaryUrl);
    if (primary.isNotEmpty) return primary;

    final resolvedUserId = await _resolveUserIdFromTrades(query);
    if (resolvedUserId != null && resolvedUserId != query) {
      final fallbackUrl =
          '${_baseUrl()}/publications/trades/user/$resolvedUserId';
      final fallback = await _fetchUserTradesFromUrl(fallbackUrl);
      if (fallback.isNotEmpty) return fallback;
    }

    final allPosts = await fetchPosts();
    final allowedIds = {
      query,
      if (resolvedUserId != null) resolvedUserId,
    };
    return allPosts
        .where((p) => allowedIds.contains(p.traderId))
        .toList();
  }

  Future<List<Product>> fetchPosts() async {
    debugPrint('\n' + '=' * 80);
    debugPrint('🚀 PostsService.fetchPosts - INICIANDO CARGA DE PUBLICACIONES');
    debugPrint('=' * 80);

    // Según swagger.yaml las publicaciones (trades) están en /api/publications/trades
    final url = '${_baseUrl()}/publications/trades';
    debugPrint('🌐 URL: $url');

    // Obtener token (requerido según swagger)
    var token = await SessionManager.getToken();
    debugPrint(
      '🔑 Token obtenido: ${token != null ? "[${token.length} chars]" : "NULL"}',
    );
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
        print(
          'PostsService.fetchPosts - token preview: ${token.length > 10 ? '${token.substring(0, 10)}...' : token}',
        );
      } catch (_) {}

      final authResponse = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print(
        'PostsService.fetchPosts - GET (auth) $url -> ${authResponse.statusCode}',
      );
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
            } else if (d is Map && d['docs'] != null)
              items = List.from(d['docs']);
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

        debugPrint(
          '\n🔍 PostsService.fetchPosts - Parseando ${items.length} items...',
        );
        return items.map<Product>((item) {
          // 🔍 DEBUG: Imprimir item completo para inspección
          debugPrint('\n📦 Item recibido (AUTH):');
          debugPrint('   Raw data: $item');

          // Log específico para campos de estado
          if (item is Map) {
            debugPrint('   🔎 Campos de estado en JSON:');
            debugPrint('      publication_state: ${item['publication_state']}');
            debugPrint('      status: ${item['status']}');
            debugPrint('      state: ${item['state']}');
            if (item['trade'] is Map) {
              debugPrint('      trade.status: ${item['trade']['status']}');
              debugPrint('      trade.state: ${item['trade']['state']}');
              debugPrint(
                '      trade.publication_state: ${item['trade']['publication_state']}',
              );
            }
          }

          final id = item is Map
              ? (item['_id'] ??
                    item['publication_id'] ??
                    item['id'] ??
                    item['uuid'] ??
                    '')
              : '';
          final title = item is Map
              ? (item['title'] ?? item['name'] ?? '')
              : '';
          final description = item is Map
              ? (item['description'] ?? item['desc'] ?? '')
              : '';

          debugPrint('   📋 ID: $id');
          debugPrint('   📝 Title: $title');
          debugPrint(
            '   📄 Description: ${description.length > 50 ? description.substring(0, 50) + "..." : description}',
          );
          String imageUrl = '';
          try {
            if (item is Map && item['publication_media'] != null) {
              // Verificar si publication_media es un objeto (Map) o una lista
              if (item['publication_media'] is Map) {
                imageUrl = item['publication_media']['media_url'] ?? '';
                print('🖼️ Imagen desde publication_media (Map): $imageUrl');
              } else if (item['publication_media'] is List &&
                  item['publication_media'].isNotEmpty) {
                imageUrl = item['publication_media'][0]['media_url'] ?? '';
                print('🖼️ Imagen desde publication_media (List): $imageUrl');
              }
            }
          } catch (e) {
            print('⚠️ Error al obtener publication_media: $e');
          }
          if (imageUrl.isEmpty) {
            imageUrl = item is Map
                ? (item['imageUrl'] ??
                      item['image'] ??
                      item['picture'] ??
                      item['media_url'] ??
                      '')
                : '';
            if (imageUrl.isNotEmpty) {
              print('🖼️ Imagen desde campos alternativos: $imageUrl');
            }
          }
          // Parsear ecoPoints - el backend devuelve 'price' directamente
          int? price;
          if (item is Map) {
            // Prioridad 1: campo 'price' directo
            if (item['price'] != null) {
              price = item['price'] is int
                  ? item['price']
                  : int.tryParse('${item['price']}');
            }
            // Prioridad 2: dentro de 'trade'
            else if (item['trade'] != null &&
                item['trade']['points_price'] != null) {
              price = item['trade']['points_price'] is int
                  ? item['trade']['points_price']
                  : int.tryParse('${item['trade']['points_price']}');
            }
            // Prioridad 3: campo 'ecoPoints'
            else if (item['price'] != null) {
              price = item['price'] is int
                  ? item['price']
                  : int.tryParse('${item['price']}');
            }
          }

          debugPrint(
            '   💰 EcoPoints: ${price ?? "null"} (campo: ${item is Map ? (item['price'] != null
                      ? "price"
                      : item['trade']?['points_price'] != null
                      ? "trade.points_price"
                      : item['price'] != null
                      ? "price"
                      : "none") : "none"})',
          );

          // Parsear traderId - el backend devuelve 'author' directamente
          final traderId = item is Map
              ? (item['author'] ??
                    item['client_id'] ??
                    item['institution_id'] ??
                    item['userId'] ??
                    item['traderId'] ??
                    '')
              : '';

          debugPrint(
            '   💰 EcoPoints: $price (campo: ${item is Map ? (item['price'] != null
                      ? "price"
                      : item['trade']?['points_price'] != null
                      ? "trade.points_price"
                      : "price") : "none"})',
          );
          debugPrint(
            '   👤 TraderID: $traderId (campo: ${item is Map ? (item['author'] != null ? "author" : "other") : "none"})',
          );
          String? tradeId;
          try {
            if (item is Map && item['trade'] is Map) {
              final t = item['trade'] as Map;
              tradeId = (t['trade_id'] ?? t['_id'] ?? t['id'] ?? t['uuid'])
                  ?.toString();
            }
          } catch (_) {}

          final finalImageUrl = imageUrl.toString().isNotEmpty
              ? imageUrl.toString()
              : null;

          final status = _parseStatus(item);

          // DEBUG TEMPORAL: Ver estructura completa del item para item_state
          debugPrint('🔎 ANTES de _parseItemState para producto: $title');
          if (item is Map) {
            debugPrint('   Campos del item: ${item.keys.toList()}');
            debugPrint('   item[item_state] = ${item['item_state']}');
            debugPrint('   item[itemState] = ${item['itemState']}');
            if (item['trade'] is Map) {
              final trade = item['trade'] as Map;
              debugPrint('   Campos del trade: ${trade.keys.toList()}');
              debugPrint('   trade[item_state] = ${trade['item_state']}');
              debugPrint('   trade[itemState] = ${trade['itemState']}');
            }
          }

          final itemState = _parseItemState(item);

          debugPrint('   ✅ Producto parseado completamente (auth):');
          debugPrint('      - Title: $title');
          debugPrint('      - ID: $id');
          debugPrint('      - TradeID: $tradeId');
          debugPrint('      - ImageURL: $finalImageUrl');
          debugPrint('      - EcoPoints: $price');
          debugPrint('      - TraderID: $traderId');
          debugPrint('      - Status: $status');
          debugPrint('      - ItemState: $itemState');

          return Product(
            id: id.toString(),
            title: title.toString(),
            description: description.toString(),
            imageUrl: finalImageUrl,
            price: price,
            traderId: traderId.toString(),
            tradeId: tradeId,
            status: status,
            itemState: itemState,
          );
        }).where((product) => product.status.toLowerCase() == 'pending').toList();
      }
      // if authResponse not 200 continue to try unauthenticated
      if (authResponse.statusCode == 401 || authResponse.statusCode == 403) {
        print(
          'PostsService.fetchPosts - auth failed (${authResponse.statusCode}), trying unauthenticated GET',
        );
      }
    }

    // If there's still no token, try to read cached token via AuthLocalDataSource (DI)
    if (token == null) {
      try {
        print(
          'PostsService.fetchPosts - SessionManager.isLoggedIn=${SessionManager.isLoggedIn}',
        );
        final authLocal = di.sl<AuthLocalDataSource>();
        final tokenModel = await authLocal.getCachedToken();
        if (tokenModel != null) {
          token = tokenModel.token;
          print(
            'PostsService.fetchPosts - got token from AuthLocalDataSource (cache)',
          );
          await SessionManager.saveToken(token);

          // Now that we have a token, try authenticated GET immediately
          try {
            print(
              'PostsService.fetchPosts - trying authenticated GET after cache retrieval',
            );
            final authResponse2 = await http.get(
              Uri.parse(url),
              headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer $token',
              },
            );
            print(
              'PostsService.fetchPosts - GET (auth2) $url -> ${authResponse2.statusCode}',
            );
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
                  } else if (d is Map && d['docs'] != null)
                    items = List.from(d['docs']);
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

              debugPrint(
                '\n🔍 PostsService.fetchPosts (auth2-cache) - Parseando ${items.length} items...',
              );
              return items.map<Product>((item) {
                debugPrint('\n📦 Item recibido (auth2-cache):');
                debugPrint('   Raw data: $item');

                // Log específico para campos de estado
                if (item is Map) {
                  debugPrint('   🔎 Campos de estado en JSON:');
                  debugPrint(
                    '      publication_state: ${item['publication_state']}',
                  );
                  debugPrint('      status: ${item['status']}');
                  debugPrint('      state: ${item['state']}');
                  if (item['trade'] is Map) {
                    debugPrint(
                      '      trade.status: ${item['trade']['status']}',
                    );
                    debugPrint('      trade.state: ${item['trade']['state']}');
                    debugPrint(
                      '      trade.publication_state: ${item['trade']['publication_state']}',
                    );
                  }
                }

                final id = item is Map
                    ? (item['_id'] ??
                          item['publication_id'] ??
                          item['id'] ??
                          item['uuid'] ??
                          '')
                    : '';
                final title = item is Map
                    ? (item['title'] ?? item['name'] ?? '')
                    : '';
                final description = item is Map
                    ? (item['description'] ?? item['desc'] ?? '')
                    : '';

                debugPrint('   📋 ID: $id');
                debugPrint('   📝 Title: $title');

                String imageUrl = '';
                try {
                  if (item is Map && item['publication_media'] != null) {
                    if (item['publication_media'] is Map) {
                      imageUrl = item['publication_media']['media_url'] ?? '';
                    } else if (item['publication_media'] is List &&
                        item['publication_media'].isNotEmpty) {
                      imageUrl =
                          item['publication_media'][0]['media_url'] ?? '';
                    }
                  }
                } catch (_) {}
                if (imageUrl.isEmpty) {
                  imageUrl = item is Map
                      ? (item['imageUrl'] ??
                            item['image'] ??
                            item['picture'] ??
                            item['media_url'] ??
                            '')
                      : '';
                }

                // Parsear ecoPoints - el backend devuelve 'price' directamente (MISMO CÓDIGO)
                int? price;
                if (item is Map) {
                  if (item['price'] != null) {
                    price = item['price'] is int
                        ? item['price']
                        : int.tryParse('${item['price']}');
                  } else if (item['trade'] != null &&
                      item['trade']['points_price'] != null) {
                    price = item['trade']['points_price'] is int
                        ? item['trade']['points_price']
                        : int.tryParse('${item['trade']['points_price']}');
                  } else if (item['price'] != null) {
                    price = item['price'] is int
                        ? item['price']
                        : int.tryParse('${item['price']}');
                  }
                }

                // Parsear traderId - el backend devuelve 'author' directamente (MISMO CÓDIGO)
                final traderId = item is Map
                    ? (item['author'] ??
                          item['client_id'] ??
                          item['institution_id'] ??
                          item['userId'] ??
                          item['traderId'] ??
                          '')
                    : '';

                debugPrint('   💰 EcoPoints: ${price ?? "null"}');
                debugPrint('   👤 TraderID: $traderId');

                String? tradeId;
                try {
                  if (item is Map && item['trade'] is Map) {
                    final t = item['trade'] as Map;
                    tradeId =
                        (t['trade_id'] ?? t['_id'] ?? t['id'] ?? t['uuid'])
                            ?.toString();
                  }
                } catch (_) {}

                final finalImageUrl = imageUrl.toString().isNotEmpty
                    ? imageUrl.toString()
                    : null;

                final status = _parseStatus(item);
                final itemState = _parseItemState(item);

                debugPrint(
                  '   ✅ Producto parseado completamente (auth2-cache):',
                );
                debugPrint('      - Status: $status');
                debugPrint('      - ItemState: $itemState');

                return Product(
                  id: id.toString(),
                  title: title.toString(),
                  description: description.toString(),
                  imageUrl: finalImageUrl,
                  price: price,
                  traderId: traderId.toString(),
                  tradeId: tradeId,
                  status: status,
                  itemState: itemState,
                );
              }).where((product) => product.status.toLowerCase() == 'pending').toList();
            }
          } catch (e) {
            print('PostsService.fetchPosts - error on auth2 GET: $e');
          }
        } else {
          print(
            'PostsService.fetchPosts - no token in AuthLocalDataSource cache',
          );
        }
      } catch (e) {
        print(
          'PostsService.fetchPosts - error reading AuthLocalDataSource: $e',
        );
      }
    }

    // Try unauthenticated GET as fallback (some deployments allow public GET)
    final response = await http.get(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
    );
    print(
      'PostsService.fetchPosts - GET (unauth) $url -> ${response.statusCode}',
    );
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
          } else if (d is Map && d['docs'] != null)
            items = List.from(d['docs']);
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

      debugPrint(
        '\n🔍 PostsService.fetchPosts (unauth) - Parseando ${items.length} items...',
      );
      return items.map<Product>((item) {
        debugPrint('\n📦 Item recibido (UNAUTH):');
        debugPrint('   Raw data: $item');

        // Log específico para campos de estado
        if (item is Map) {
          debugPrint('   🔎 Campos de estado en JSON:');
          debugPrint('      publication_state: ${item['publication_state']}');
          debugPrint('      status: ${item['status']}');
          debugPrint('      state: ${item['state']}');
          if (item['trade'] is Map) {
            debugPrint('      trade.status: ${item['trade']['status']}');
            debugPrint('      trade.state: ${item['trade']['state']}');
            debugPrint(
              '      trade.publication_state: ${item['trade']['publication_state']}',
            );
          }
        }

        final id = item is Map
            ? (item['_id'] ??
                  item['publication_id'] ??
                  item['id'] ??
                  item['uuid'] ??
                  '')
            : '';
        final title = item is Map ? (item['title'] ?? item['name'] ?? '') : '';
        final description = item is Map
            ? (item['description'] ?? item['desc'] ?? '')
            : '';

        debugPrint('   📋 ID: $id');
        debugPrint('   📝 Title: $title');
        debugPrint(
          '   📄 Description: ${description.length > 50 ? description.substring(0, 50) + "..." : description}',
        );

        String imageUrl = '';
        try {
          if (item is Map && item['publication_media'] != null) {
            if (item['publication_media'] is Map) {
              imageUrl = item['publication_media']['media_url'] ?? '';
            } else if (item['publication_media'] is List &&
                item['publication_media'].isNotEmpty) {
              imageUrl = item['publication_media'][0]['media_url'] ?? '';
            }
          }
        } catch (_) {}
        if (imageUrl.isEmpty) {
          imageUrl = item is Map
              ? (item['imageUrl'] ??
                    item['image'] ??
                    item['picture'] ??
                    item['media_url'] ??
                    '')
              : '';
        }

        // Parsear ecoPoints - el backend devuelve 'price' directamente (MISMO CÓDIGO QUE BLOQUE AUTENTICADO)
        int? price;
        if (item is Map) {
          // Prioridad 1: campo 'price' directo
          if (item['price'] != null) {
            price = item['price'] is int
                ? item['price']
                : int.tryParse('${item['price']}');
          }
          // Prioridad 2: dentro de 'trade'
          else if (item['trade'] != null &&
              item['trade']['points_price'] != null) {
            price = item['trade']['points_price'] is int
                ? item['trade']['points_price']
                : int.tryParse('${item['trade']['points_price']}');
          }
          // Prioridad 3: campo 'price'
          else if (item['price'] != null) {
            price = item['price'] is int
                ? item['price']
                : int.tryParse('${item['price']}');
          }
        }

        // Parsear traderId - el backend devuelve 'author' directamente (MISMO CÓDIGO QUE BLOQUE AUTENTICADO)
        final traderId = item is Map
            ? (item['author'] ??
                  item['client_id'] ??
                  item['institution_id'] ??
                  item['userId'] ??
                  item['traderId'] ??
                  '')
            : '';

        debugPrint(
          '   💰 EcoPoints: ${price ?? "null"} (campo: ${item is Map ? (item['price'] != null
                    ? "price"
                    : item['trade']?['points_price'] != null
                    ? "trade.points_price"
                    : item['price'] != null
                    ? "price"
                    : "none") : "none"})',
        );
        debugPrint(
          '   👤 TraderID: $traderId (campo: ${item is Map ? (item['author'] != null ? "author" : "other") : "none"})',
        );

        String? tradeId;
        try {
          if (item is Map && item['trade'] is Map) {
            final t = item['trade'] as Map;
            tradeId = (t['trade_id'] ?? t['_id'] ?? t['id'] ?? t['uuid'])
                ?.toString();
          }
        } catch (_) {}

        final finalImageUrl = imageUrl.toString().isNotEmpty
            ? imageUrl.toString()
            : null;

        final status = _parseStatus(item);

        // DEBUG TEMPORAL: Ver estructura completa del item para item_state
        debugPrint('🔎 ANTES de _parseItemState para producto: $title');
        if (item is Map) {
          debugPrint('   Campos del item: ${item.keys.toList()}');
          debugPrint('   item[item_state] = ${item['item_state']}');
          debugPrint('   item[itemState] = ${item['itemState']}');
          if (item['trade'] is Map) {
            final trade = item['trade'] as Map;
            debugPrint('   Campos del trade: ${trade.keys.toList()}');
            debugPrint('   trade[item_state] = ${trade['item_state']}');
            debugPrint('   trade[itemState] = ${trade['itemState']}');
          }
        }

        final itemState = _parseItemState(item);

        debugPrint('   ✅ Producto parseado completamente (unauth):');
        debugPrint('      - Title: $title');
        debugPrint('      - ID: $id');
        debugPrint('      - TradeID: $tradeId');
        debugPrint('      - ImageURL: $finalImageUrl');
        debugPrint('      - EcoPoints: $price');
        debugPrint('      - TraderID: $traderId');
        debugPrint('      - Status: $status');
        debugPrint('      - ItemState: $itemState');

        return Product(
          id: id.toString(),
          title: title.toString(),
          description: description.toString(),
          imageUrl: finalImageUrl,
          price: price,
          traderId: traderId.toString(),
          tradeId: tradeId,
          status: status,
          itemState: itemState,
        );
      }).where((product) => product.status.toLowerCase() == 'pending').toList();
    } else {
      if (response.statusCode == 401 || response.statusCode == 403) {
        throw Exception(
          'Acceso denegado al obtener publicaciones: ${response.statusCode}. Token inválido o expirado.',
        );
      }
      throw Exception(
        'Error fetching posts: ${response.statusCode} ${response.body}',
      );
    }
  }

  Future<Product> createPost({
    required String title,
    required String description,
    File? imageFile,
    String? imageUrl,
    required int price,
    String itemState =
        'New', // Valores: New, Little_used, Widely_used, Bad_condition
  }) async {
    final url = '${_baseUrl()}/publications/trades';

    // Ensure token is available for authenticated requests
    var token = await SessionManager.getToken();
    if (token == null) {
      // 1) Try secure storage fallback
      try {
        const storage = FlutterSecureStorage();
        final t = await storage.read(key: 'jwt_token');
        if (t != null) {
          await SessionManager.saveToken(t);
          token = t;
        }
      } catch (_) {}

      // 2) Try DI AuthLocalDataSource cache as last resort
      if (token == null) {
        try {
          final authLocal = di.sl<AuthLocalDataSource>();
          final tokenModel = await authLocal.getCachedToken();
          if (tokenModel != null) {
            token = tokenModel.token;
            await SessionManager.saveToken(token);
          }
        } catch (_) {}
      }
    }

    if (token == null) {
      throw Exception('No hay token de autenticación');
    }

    try {
      print(
        'PostsService.createPost - token preview: ${token.length > 10 ? '${token.substring(0, 10)}...' : token}',
      );
    } catch (_) {}

    // Crear MultipartRequest en lugar de JSON
    final request = http.MultipartRequest('POST', Uri.parse(url));

    // Añadir headers de autenticación
    request.headers['Authorization'] = 'Bearer $token';

    // Añadir SOLO los campos exactos que el backend espera
    request.fields['title'] = title;
    request.fields['description'] = description;
    request.fields['itemState'] = itemState; // Usar el parámetro recibido
    request.fields['pointsPrice'] = price.toString();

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
            'file',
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
    print('   itemState: $itemState');
    print('   pointsPrice: $price');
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
        print('📦 PostsService.createPost - Data type: ${data.runtimeType}');
        final item = data is Map && data['data'] != null ? data['data'] : data;
        print('📦 PostsService.createPost - Item extraído: $item');
        print('📦 PostsService.createPost - Item type: ${item.runtimeType}');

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

        // Parsear ecoPoints usando los mismos campos que fetchPosts
        int? priceR;
        if (item is Map) {
          if (item['price'] != null) {
            priceR = item['price'] is int
                ? item['price']
                : int.tryParse('${item['price']}');
          } else if (item['trade'] != null &&
              item['trade']['points_price'] != null) {
            priceR = item['trade']['points_price'] is int
                ? item['trade']['points_price']
                : int.tryParse('${item['trade']['points_price']}');
          } else if (item['price'] != null) {
            priceR = item['price'] is int
                ? item['price']
                : int.tryParse('${item['price']}');
          }
        }

        // Parsear traderId usando 'author' como fetchPosts
        final traderId =
            item['author'] ??
            item['userId'] ??
            item['traderId'] ??
            item['client_id'] ??
            '';

        final status = _parseStatus(item);
        final itemState = _parseItemState(item);

        debugPrint('💰 createPost - EcoPoints parseados: ${priceR ?? "null"}');
        debugPrint('👤 createPost - TraderID parseado: $traderId');
        debugPrint('📋 createPost - RESUMEN COMPLETO del producto creado:');
        debugPrint('   - ID: $id');
        debugPrint('   - Title: $titleR');
        debugPrint('   - Description: $descriptionR');
        debugPrint('   - ImageURL: $imageUrlR');
        debugPrint('   - Price: $priceR');
        debugPrint('   - TraderID: $traderId');
        debugPrint('   - Campos originales del backend:');
        if (item is Map) {
          item.forEach((key, value) {
            debugPrint('     - $key: $value');
          });
        }

        final productCreated = Product(
          id: id.toString(),
          title: titleR.toString(),
          description: descriptionR.toString(),
          imageUrl: imageUrlR.toString().isNotEmpty
              ? imageUrlR.toString()
              : null,
          price: priceR,
          traderId: traderId.toString(),
          status: status,
          itemState: itemState,
        );

        debugPrint('✅ Producto creado y parseado exitosamente!');
        debugPrint(
          '   Para verificar, compara estos datos con los que aparecen en fetchPosts',
        );

        return productCreated;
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

  /// Obtener publicaciones filtradas por estado
  /// Endpoints:
  /// - GET /api/publications/trades/status/pending
  /// - GET /api/publications/trades/status/completed
  /// - GET /api/publications/trades/status/cancelled
  Future<List<Product>> fetchPostsByStatus(String status) async {
    debugPrint('\n' + '=' * 80);
    debugPrint(
      '🚀 PostsService.fetchPostsByStatus - INICIANDO CARGA DE PUBLICACIONES CON FILTRO',
    );
    debugPrint('   Status: $status');
    debugPrint('=' * 80);

    // Validar estado
    const validStates = ['pending', 'completed', 'cancelled'];
    final normalizedStatus = status.toLowerCase();
    if (!validStates.contains(normalizedStatus)) {
      debugPrint('❌ Estado inválido: $status');
      return [];
    }

    final url = '${_baseUrl()}/publications/trades/status/$normalizedStatus';
    debugPrint('🌐 URL: $url');

    var token = await SessionManager.getToken();
    debugPrint(
      '🔑 Token obtenido: ${token != null ? "[${token.length} chars]" : "NULL"}',
    );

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
        final authResponse = await http.get(
          Uri.parse(url),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );

        print(
          'PostsService.fetchPostsByStatus - GET $url -> ${authResponse.statusCode}',
        );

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
              } else if (d is Map && d['docs'] != null) {
                items = List.from(d['docs']);
              }
            } else if (body['posts'] != null) {
              items = List.from(body['posts']);
            } else if (body['docs'] != null) {
              items = List.from(body['docs']);
            }
          }

          debugPrint(
            '📦 PostsService.fetchPostsByStatus - Parseando ${items.length} items...',
          );

          return items.map<Product>((item) {
            final id = item is Map
                ? (item['publication_id'] ?? item['_id'] ?? item['id'] ?? '')
                : '';
            final title = item is Map
                ? (item['title'] ?? item['name'] ?? '')
                : '';
            final description = item is Map
                ? (item['description'] ?? item['desc'] ?? '')
                : '';

            String imageUrl = '';
            try {
              if (item is Map && item['publication_media'] != null) {
                if (item['publication_media'] is Map) {
                  imageUrl = item['publication_media']['media_url'] ?? '';
                } else if (item['publication_media'] is List &&
                    item['publication_media'].isNotEmpty) {
                  imageUrl = item['publication_media'][0]['media_url'] ?? '';
                }
              }
            } catch (e) {
              print('⚠️ Error al obtener publication_media: $e');
            }

            if (imageUrl.isEmpty) {
              imageUrl = item is Map
                  ? (item['imageUrl'] ??
                        item['image'] ??
                        item['media_url'] ??
                        '')
                  : '';
            }

            int? price;
            if (item is Map) {
              if (item['trade'] != null &&
                  item['trade']['points_price'] != null) {
                price = item['trade']['points_price'] is int
                    ? item['trade']['points_price']
                    : int.tryParse('${item['trade']['points_price']}');
              }
            }

            final traderId = item is Map
                ? (item['client_id'] ?? item['author'] ?? '')
                : '';

            // No extraemos tradeId aquí, el publication_id es suficiente
            String? tradeId;

            final finalImageUrl = imageUrl.toString().isNotEmpty
                ? imageUrl.toString()
                : null;
            final itemState = _parseItemState(item);

            return Product(
              id: id.toString(),
              title: title.toString(),
              description: description.toString(),
              imageUrl: finalImageUrl,
              price: price,
              traderId: traderId.toString(),
              tradeId: tradeId,
              status: normalizedStatus,
              itemState: itemState,
            );
          }).toList();
        }
      } catch (e) {
        debugPrint('❌ Error al obtener posts filtrados por estado: $e');
      }
    }

    return [];
  }

  /// Actualizar una publicación existente. Requiere autenticación.
  /// Similar a createPost pero actualiza un producto existente.
  /// Endpoint: PATCH /api/publications/trades/{id}/body
  ///
  /// @deprecated Usar [updateTradeContent] en su lugar, que retorna el objeto Product actualizado
  @Deprecated('Usar updateTradeContent que retorna el Product actualizado')
  Future<bool> updatePost({
    required String tradeId,
    required String title,
    required String description,
    File? imageFile,
  }) async {
    try {
      // El backend espera: PATCH /api/publications/trades/:id/body
      final url = Uri.parse('${_baseUrl()}/publications/trades/$tradeId/body');
      final token = await SessionManager.getToken();

      var request = http.MultipartRequest('PATCH', url);
      request.headers['Authorization'] = 'Bearer $token';

      request.fields['title'] = title;
      request.fields['description'] = description;

      if (imageFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'image', // Debe coincidir con el nombre que espera tu middleware
            imageFile.path,
            contentType: MediaType('image', 'jpeg'),
          ),
        );
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      return response.statusCode == 200;
    } catch (e) {
      print('Error en updatePost: $e');
      return false;
    }
  }

  Future<Product?> updateTradeContent({
    required String tradeId,
    required String title,
    required String description,
    int? pointsPrice,
    File? imageFile,
    bool removeImage = false,
  }) async {
    try {
      final url = Uri.parse('${_baseUrl()}/publications/trades/$tradeId/body');
      var token = await SessionManager.getToken();
      if (token == null) {
        // secure storage fallback
        try {
          const storage = FlutterSecureStorage();
          final t = await storage.read(key: 'jwt_token');
          if (t != null) {
            await SessionManager.saveToken(t);
            token = t;
          }
        } catch (_) {}
        // DI cache fallback
        if (token == null) {
          try {
            final authLocal = di.sl<AuthLocalDataSource>();
            final tokenModel = await authLocal.getCachedToken();
            if (tokenModel != null) {
              token = tokenModel.token;
              await SessionManager.saveToken(token);
            }
          } catch (_) {}
        }
        if (token == null) {
          throw Exception('No hay token de autenticación');
        }
      }

      var request = http.MultipartRequest('PATCH', url);
      request.headers['Authorization'] = 'Bearer $token';
      request.fields['title'] = title;
      request.fields['description'] = description;

      // Enviar flag de eliminación si no hay imagen nueva
      if (imageFile == null && removeImage) {
        request.fields['removeImage'] = 'true';
        debugPrint('   removeImage=true (sin nueva imagen)');
      }

      // Añadir pointsPrice si se proporciona
      if (pointsPrice != null) {
        request.fields['pointsPrice'] = pointsPrice.toString();
      }

      // Añadir imagen si se proporciona
      if (imageFile != null) {
        try {
          final bytes = await imageFile.readAsBytes();
          final fileName = imageFile.path
              .split(Platform.isWindows ? '\\' : '/')
              .last;

          // Validar formato
          bool isJpeg =
              (bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF);
          bool isPng =
              (bytes[0] == 0x89 &&
              bytes[1] == 0x50 &&
              bytes[2] == 0x4E &&
              bytes[3] == 0x47);

          MediaType contentType;
          if (isJpeg) {
            contentType = MediaType('image', 'jpeg');
          } else if (isPng) {
            contentType = MediaType('image', 'png');
          } else {
            throw Exception('Formato de imagen no soportado. Solo JPEG y PNG.');
          }

          request.files.add(
            http.MultipartFile.fromBytes(
              'file',
              bytes,
              filename: fileName,
              contentType: contentType,
            ),
          );
          debugPrint('✅ Imagen agregada para actualización: $fileName');
        } catch (e) {
          debugPrint('❌ Error procesando imagen: $e');
          rethrow;
        }
      }

      debugPrint('📤 Actualizando trade $tradeId:');
      debugPrint('   - Title: $title');
      debugPrint('   - Description: $description');
      debugPrint('   - PointsPrice: ${pointsPrice ?? "sin cambios"}');
      debugPrint(
        '   - Image: ${imageFile != null ? "nueva imagen" : "sin cambios"}',
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint('📥 Respuesta updateTradeContent: ${response.statusCode}');
      debugPrint('📥 Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final item = data is Map && data['data'] != null ? data['data'] : data;

        debugPrint('✅ Trade actualizado exitosamente');
        debugPrint('📦 Data recibida: $item');

        // Parsear la respuesta similar a createPost
        final id = item['publication_id'] ?? item['id'] ?? tradeId;
        final titleR = item['title'] ?? title;
        final descriptionR = item['description'] ?? description;

        // Extraer imageUrl de publication_media
        String? imageUrlR;
        if (item is Map) {
          if (item['publication_media'] != null) {
            if (item['publication_media'] is Map) {
              imageUrlR = item['publication_media']['media_url']?.toString();
            } else if (item['publication_media'] is List &&
                item['publication_media'].isNotEmpty) {
              imageUrlR = item['publication_media'][0]['media_url']?.toString();
            }
          }
        }
        
        // Si la respuesta no tiene publication_media y se marcó removeImage, imagen es null
        // Si no se proporcionó imagen y no se marcó removeImage, mantener placeholder
        final finalImageUrl = imageUrlR ?? 
            (removeImage && imageFile == null ? null : 'assets/images/ecomap_logo.png');

        // Extraer price de trade.points_price
        int? priceR;
        if (item is Map &&
            item['trade'] != null &&
            item['trade']['points_price'] != null) {
          priceR = item['trade']['points_price'] is int
              ? item['trade']['points_price']
              : int.tryParse('${item['trade']['points_price']}');
        }

        // Extraer traderId (client_id)
        final traderId = item['client_id'] ?? '';

        final statusR = _parseStatus(item);
        final itemStateR = _parseItemState(item);

        debugPrint('   Parsed - ID: $id, Price: $priceR, ImageURL: $finalImageUrl, RemoveImage: $removeImage');

        return Product(
          id: id.toString(),
          title: titleR.toString(),
          description: descriptionR.toString(),
          imageUrl: finalImageUrl,
          price: priceR,
          traderId: traderId.toString(),
          status: statusR,
          itemState: itemStateR,
        );
      } else {
        debugPrint(
          '❌ Error en actualización: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } catch (e) {
      debugPrint('❌ Error en updateTradeContent: $e');
      return null;
    }
  }

  Future<bool> updateTradeStatus({
    required String tradeId,
    required String status,
  }) async {
    try {
      // Para trades, el backend expone PATCH /api/publications/trades/{id}/state
      final url = Uri.parse('${_baseUrl()}/publications/trades/$tradeId/state');
      var token = await SessionManager.getToken();
      if (token == null) {
        try {
          const storage = FlutterSecureStorage();
          final t = await storage.read(key: 'jwt_token');
          if (t != null) {
            await SessionManager.saveToken(t);
            token = t;
          }
        } catch (_) {}
        if (token == null) {
          try {
            final authLocal = di.sl<AuthLocalDataSource>();
            final tokenModel = await authLocal.getCachedToken();
            if (tokenModel != null) {
              token = tokenModel.token;
              await SessionManager.saveToken(token);
            }
          } catch (_) {}
        }
        if (token == null) {
          throw Exception('No hay token de autenticación');
        }
      }

      final normalized = _normalizeTradeState(status);
      debugPrint(
        '📤 updateTradeStatus PATCH $url con state=$normalized (original: $status)',
      );

      final response = await http.patch(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'state': normalized}),
      );

      debugPrint('📥 Respuesta updateTradeStatus: ${response.statusCode}');
      debugPrint('📥 Body: ${response.body}');

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('❌ Error en updateTradeStatus: $e');
      return false;
    }
  }

  /// Eliminar una publicación por id. Requiere autenticación.
  /// Eliminar una publicación. Se intenta primero por `tradeId` (si se pasa),
  /// luego por `publicationId`.
  // En posts_service.dart
  Future<bool> deletePost(String id) async {
    try {
      // El backend espera: DELETE /api/publications/:id
      final url = '${_baseUrl()}/publications/$id';
      print('Enviando DELETE a: $url');

      final response = await SessionManager.deleteWithAuth(url);

      if (response.statusCode == 200 || response.statusCode == 204) {
        return true;
      } else {
        print('Error al eliminar: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      print('Excepción en deletePost: $e');
      return false;
    }
  }

  /// Obtener los trades del usuario actual con un estado específico
  /// Endpoints:
  /// - GET /api/publications/trades/user/{username}/completed
  /// - GET /api/publications/trades/user/{username}/pending
  /// - GET /api/publications/trades/user/{username}/cancelled
  ///
  /// @param status: 'completed', 'pending', o 'cancelled'
  /// @return Lista de productos del usuario filtrados por estado
  Future<List<Product>> fetchUserTradesByStatus(String status) async {
    debugPrint('\n' + '=' * 80);
    debugPrint(
      '🚀 PostsService.fetchUserTradesByStatus - OBTENIENDO TRADES DEL USUARIO',
    );
    debugPrint('   Status: $status');
    debugPrint('=' * 80);

    // Validar estado
    const validStates = ['pending', 'completed', 'cancelled'];
    final normalizedStatus = status.toLowerCase();
    if (!validStates.contains(normalizedStatus)) {
      debugPrint('❌ Estado inválido: $status');
      return [];
    }

    try {
      // Obtener usuario actual para usar su username/ID
      final token = await SessionManager.getToken();
      if (token == null) {
        debugPrint('❌ No hay token de autenticación');
        return [];
      }

      // Intentar obtener el usuario actual primero
      final currentUser = await _getCurrentUserIdentifier();
      if (currentUser == null) {
        debugPrint('❌ No se pudo obtener el identificador del usuario actual');
        return [];
      }

      final url = '${_baseUrl()}/publications/trades/user/$currentUser/$normalizedStatus';
      debugPrint('🌐 URL: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('📥 Response Status: ${response.statusCode}');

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
            } else if (d is Map && d['docs'] != null) {
              items = List.from(d['docs']);
            }
          } else if (body['posts'] != null) {
            items = List.from(body['posts']);
          } else if (body['docs'] != null) {
            items = List.from(body['docs']);
          }
        }

        debugPrint('📦 Parseando ${items.length} items con estado: $normalizedStatus');

        return items.map<Product>((item) => _mapItemToProduct(item)).toList();
      } else {
        debugPrint('❌ Error HTTP ${response.statusCode}: ${response.body}');
        return [];
      }
    } catch (e) {
      debugPrint('❌ Error al obtener trades del usuario por estado: $e');
      return [];
    }
  }

  /// Obtener el identificador del usuario actual (username o ID)
  /// Intenta primero mediante SessionManager, luego mediante el endpoint /api/users/me
  Future<String?> _getCurrentUserIdentifier() async {
    try {
      final token = await SessionManager.getToken();
      if (token == null) return null;

      // Intentar obtener del endpoint /api/users/me
      final url = Uri.parse('${_baseUrl()}/users/me');
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        
        // Buscar el identificador en diferentes ubicaciones
        String? identifier;
        
        if (body is Map) {
          final data = body['data'] ?? body;
          identifier = data['username'] ?? 
                      data['user_id'] ?? 
                      data['id'] ?? 
                      data['uid'];
        }

        if (identifier != null) {
          debugPrint('✅ Identificador del usuario obtenido: $identifier');
          return identifier.toString();
        }
      }
    } catch (e) {
      debugPrint('⚠️ Error al obtener identificador del usuario: $e');
    }

    return null;
  }

  /// Obtener las RESERVAS del usuario actual filtradas por estado de confirmación
  /// Esto obtiene ÚNICAMENTE las solicitudes que el usuario ha hecho como solicitante
  ///
  /// @param isConfirmed: true para completed, false para pending
  /// @return Lista de productos mapeados desde las reservas del usuario actual
  Future<List<Product>> fetchUserReservationsByStatus({
    required bool isConfirmed,
  }) async {
    debugPrint('\n' + '=' * 80);
    debugPrint(
      '🚀 PostsService.fetchUserReservationsByStatus - OBTENIENDO RESERVAS DEL USUARIO',
    );
    debugPrint('   Estado: ${isConfirmed ? "COMPLETED (confirmed=true)" : "PENDING (confirmed=false)"}');
    debugPrint('=' * 80);

    try {
      // Obtener el ID del usuario actual PRIMERO
      final currentUserId = await _getCurrentUserId();
      if (currentUserId == null) {
        debugPrint('❌ No se pudo obtener el ID del usuario actual');
        return [];
      }
      debugPrint('✅ Usuario actual ID: $currentUserId');

      // Usar SessionManager.getWithAuth que maneja correctamente el token con reintentos
      final url = '${_baseUrl()}/reservations';
      debugPrint('🌐 URL: $url');

      final response = await SessionManager.getWithAuth(url);

      debugPrint('📥 Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        debugPrint('📦 Body decodificado (primeros 500 chars): ${response.body.substring(0, (response.body.length > 500 ? 500 : response.body.length))}');
        
        List items = [];

        if (body is List) {
          debugPrint('   Tipo: List');
          items = List.from(body);
        } else if (body is Map) {
          debugPrint('   Tipo: Map');
          debugPrint('   Keys disponibles: ${body.keys.toList()}');
          
          if (body['data'] != null) {
            final d = body['data'];
            debugPrint('   body[data] es: ${d.runtimeType}');
            if (d is List) {
              items = List.from(d);
            } else if (d is Map && d['docs'] != null) {
              items = List.from(d['docs']);
            }
          } else if (body['reservations'] != null) {
            items = List.from(body['reservations']);
          }
        }

        debugPrint('📦 Total de reservas obtenidas: ${items.length}');
        
        if (items.isEmpty) {
          debugPrint('   ⚠️ RESPUESTA VACÍA - NO HAY RESERVAS EN EL ENDPOINT');
          return [];
        }

        // Mostrar detalles de cada reserva
        debugPrint('\n📋 DETALLES DE CADA RESERVA:');
        for (int i = 0; i < items.length; i++) {
          final item = items[i];
          if (item is Map) {
            debugPrint('   [\$i] Reserva ${i + 1}:');
            debugPrint('       client_id: ${item['client_id']}');
            debugPrint('       confirmed: ${item['confirmed']}');
            debugPrint('       reservation_id: ${item['reservation_id']}');
          }
        }

        // Filtrar por:
        // 1. Ser del usuario actual (client_id == currentUserId)
        // 2. Estado de confirmación (confirmed == isConfirmed)
        debugPrint('\n🔍 APLICANDO FILTROS:');
        debugPrint('   Filtro 1: client_id == $currentUserId');
        debugPrint('   Filtro 2: confirmed == $isConfirmed');
        
        final filtered = items.where((item) {
          if (item is Map) {
            final clientId = item['client_id']?.toString() ?? '';
            final confirmed = item['confirmed'] ?? false;
            
            debugPrint('\n   Evaluando reserva:');
            debugPrint('      client_id: "$clientId" (esperado: "$currentUserId")');
            debugPrint('      confirmed: $confirmed (esperado: $isConfirmed)');
            debugPrint('      ¿client_id coincide?: ${clientId == currentUserId}');
            debugPrint('      ¿confirmed coincide?: ${confirmed == isConfirmed}');
            
            final isCurrentUserRequest = clientId == currentUserId;
            final hasCorrectStatus = confirmed == isConfirmed;
            
            final result = isCurrentUserRequest && hasCorrectStatus;
            debugPrint('      ✅ RESULTADO: $result');
            
            return result;
          }
          return false;
        }).toList();

        debugPrint('\n' + '=' * 80);
        debugPrint(
          '✅ Reservas filtradas (confirmed=$isConfirmed, client=$currentUserId): ${filtered.length}',
        );
        debugPrint('=' * 80);

        // Mapear reservas a productos
        return filtered.map<Product>((reservation) {
          return _mapReservationToProduct(reservation, isConfirmed);
        }).toList();
      } else {
        debugPrint('❌ Error HTTP ${response.statusCode}');
        debugPrint('   Body: ${response.body}');
        return [];
      }
    } catch (e) {
      debugPrint('❌ Excepción al obtener reservas: $e');
      return [];
    }
  }

  /// Obtener las reservas canceladas del usuario actual
  /// Esto obtiene ÚNICAMENTE las solicitudes rechazadas hechas por el usuario
  /// Nota: El backend debería tener un campo para indicar rechazo
  Future<List<Product>> fetchUserCancelledReservations() async {
    debugPrint('\n' + '=' * 80);
    debugPrint(
      '🚀 PostsService.fetchUserCancelledReservations - OBTENIENDO RESERVAS CANCELADAS',
    );
    debugPrint('=' * 80);

    try {
      // Obtener el ID del usuario actual PRIMERO
      final currentUserId = await _getCurrentUserId();
      if (currentUserId == null) {
        debugPrint('❌ No se pudo obtener el ID del usuario actual');
        return [];
      }
      debugPrint('👤 Usuario actual ID: $currentUserId');

      // Usar SessionManager.getWithAuth que maneja correctamente el token
      final url = '${_baseUrl()}/reservations';
      debugPrint('🌐 URL: $url');

      final response = await SessionManager.getWithAuth(url);

      debugPrint('📥 Response Status: ${response.statusCode}');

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
            } else if (d is Map && d['docs'] != null) {
              items = List.from(d['docs']);
            }
          } else if (body['reservations'] != null) {
            items = List.from(body['reservations']);
          }
        }

        debugPrint('📦 Total de reservas obtenidas: ${items.length}');

        // Filtrar por:
        // 1. Ser del usuario actual (client_id == currentUserId)
        // 2. Estado de rechazo (rejected, cancelled, etc.)
        final filtered = items.where((item) {
          if (item is Map) {
            final clientId = item['client_id']?.toString() ?? '';
            
            // IMPORTANTE: Solo mostrar reservas donde somos el solicitante
            final isCurrentUserRequest = clientId == currentUserId;
            
            if (!isCurrentUserRequest) {
              debugPrint('   ⏭️  Reserva NO del usuario actual: client_id=$clientId');
              return false;
            }
            
            // Buscar indicador de rechazo
            final rejected =
                item['rejected'] ?? item['cancelled'] ?? item['status'] == 'cancelled';
            
            if (rejected == true) {
              debugPrint('   ✅ Reserva cancelada del usuario: client_id=$clientId');
              return true;
            }
            
            return false;
          }
          return false;
        }).toList();

        debugPrint(
          '✅ Reservas canceladas del usuario actual: ${filtered.length}',
        );

        // Mapear a productos
        return filtered.map<Product>((reservation) {
          return _mapReservationToProduct(reservation, null);
        }).toList();
      } else {
        debugPrint('❌ Error HTTP ${response.statusCode}: ${response.body}');
        return [];
      }
    } catch (e) {
      debugPrint('❌ Error al obtener reservas canceladas: $e');
      return [];
    }
  }

  /// Obtener el ID del usuario actual desde el JWT token
  /// Extrae el UID de las claims del token sin hacer HTTP request
  Future<String?> _getCurrentUserId() async {
    try {
      debugPrint('\n🔍 _getCurrentUserId - OBTENIENDO ID DEL USUARIO ACTUAL');
      
      // Intentar obtener el token con reintentos
      String? token;
      
      // Primero intentar SessionManager.getToken()
      token = await SessionManager.getToken();
      debugPrint('   📋 Token desde SessionManager.getToken(): ${token != null ? "✅ Disponible" : "❌ NULL"}');
      
      // Si no está disponible, intentar desde AuthLocalDataSource
      if (token == null) {
        try {
          final authDataSource = di.sl<AuthLocalDataSource>();
          final tokenModel = await authDataSource.getCachedToken();
          if (tokenModel != null && tokenModel.token.isNotEmpty) {
            token = tokenModel.token;
            debugPrint('   📋 Token desde AuthLocalDataSource: ✅ Disponible');
          }
        } catch (_) {
          debugPrint('   📋 Token desde AuthLocalDataSource: ❌ No disponible');
        }
      }
      
      if (token == null) {
        debugPrint('   ❌ No se pudo obtener el token de ninguna fuente');
        return null;
      }
      
      // Decodificar el token para extraer el UID
      final uid = _extractUidFromToken(token);
      if (uid != null) {
        debugPrint('   ✅ UID extraído: $uid');
        return uid;
      }
      
      debugPrint('   ❌ No se pudo extraer el UID del token');
      return null;
    } catch (e) {
      debugPrint('   ❌ Excepción: $e');
      return null;
    }
  }

  /// Extrae el UID del JWT token sin validar firma
  String? _extractUidFromToken(String token) {
    try {
      // El JWT tiene 3 partes separadas por puntos
      final parts = token.split('.');
      if (parts.length != 3) {
        debugPrint('   ⚠️ Token no tiene formato JWT válido');
        return null;
      }

      // Decodificar el payload (parte 2)
      final payload = parts[1];
      
      // Agregar padding si es necesario
      String normalizedPayload = payload;
      final remainder = payload.length % 4;
      if (remainder != 0) {
        normalizedPayload += '=' * (4 - remainder);
      }

      final decoded = convert_lib.utf8.decode(base64Url.decode(normalizedPayload));
      debugPrint('   📦 Payload decodificado: $decoded');
      
      final claims = jsonDecode(decoded);
      if (claims is Map<String, dynamic>) {
        final uid = claims['uid']?.toString() ?? 
                    claims['user_id']?.toString() ?? 
                    claims['sub']?.toString();
        
        if (uid != null) {
          debugPrint('   ✅ UID encontrado: $uid');
          return uid;
        }
      }
    } catch (e) {
      debugPrint('   ⚠️ Error decodificando token: $e');
    }

    return null;
  }

  /// Mapea una reserva a un producto para mostrar en historial
  Product _mapReservationToProduct(Map<String, dynamic> reservation, bool? confirmed) {
    debugPrint('\n📦 _mapReservationToProduct - MAPEANDO RESERVA A PRODUCTO');
    debugPrint('   Entrada: $reservation');
    
    final trade = reservation['trade'] as Map<String, dynamic>? ?? {};
    final publication = trade['publication'] as Map<String, dynamic>? ?? {};

    debugPrint('   trade: $trade');
    debugPrint('   publication: $publication');

    String imageUrl = '';
    try {
      if (publication['publication_media'] != null) {
        if (publication['publication_media'] is Map) {
          imageUrl = publication['publication_media']['media_url'] ?? '';
        } else if (publication['publication_media'] is List &&
            publication['publication_media'].isNotEmpty) {
          imageUrl = publication['publication_media'][0]['media_url'] ?? '';
        }
      }
    } catch (_) {}

    debugPrint('   imageUrl: $imageUrl');

    // Determinar el estado
    String status = 'pending';
    if (confirmed == true) {
      status = 'completed';
    } else if (confirmed == false) {
      status = 'pending';
    } else {
      status = 'cancelled';
    }

    final itemState = _parseItemState(trade);

    final product = Product(
      id: publication['publication_id']?.toString() ?? reservation['reservation_id']?.toString() ?? '',
      title: publication['title']?.toString() ?? '',
      description: publication['description']?.toString() ?? '',
      imageUrl: imageUrl.isNotEmpty ? imageUrl : null,
      price: trade['points_price'] is int
          ? trade['points_price']
          : int.tryParse(trade['points_price']?.toString() ?? ''),
      traderId: publication['client_id']?.toString() ?? '',
      tradeId: reservation['reservation_id']?.toString(),
      status: status,
      itemState: itemState,
      isReserved: true,
    );

    debugPrint('   📤 Product mapeado:');
    debugPrint('      id: ${product.id}');
    debugPrint('      title: ${product.title}');
    debugPrint('      status: ${product.status}');
    debugPrint('      price: ${product.price}');
    
    return product;
  }
}

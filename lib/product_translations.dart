import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// ProductTranslationStore
///
/// Guarda las traducciones (title + description) para cada producto en un archivo
/// JSON independiente. La estructura en disco es:
/// {
///   "productId1": {
///     "translations": {
///       "es": {"title":"...","description":"..."},
///       "en": {"title":"...","description":"..."}
///     },
///     "updatedAt": "2025-10-27T..."
///   },
///   "productId2": { ... }
/// }
class ProductTranslationStore {
  ProductTranslationStore._();
  static final ProductTranslationStore instance = ProductTranslationStore._();

  static const String _fileName = 'product_translations.json';
  Map<String, dynamic>? _cache;

  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_fileName');
  }

  Future<Map<String, dynamic>> _readAll() async {
    if (_cache != null) return _cache!;
    try {
      final f = await _file();
      if (!await f.exists()) {
        _cache = {};
        return _cache!;
      }
      final contents = await f.readAsString();
      if (contents.trim().isEmpty) {
        _cache = {};
        return _cache!;
      }
      final decoded = json.decode(contents) as Map<String, dynamic>;
      _cache = decoded;
      return _cache!;
    } catch (e) {
      // On any error, return empty map but don't crash the app
      _cache = {};
      return _cache!;
    }
  }

  Future<void> _writeAll(Map<String, dynamic> data) async {
    final f = await _file();
    final encoded = const JsonEncoder.withIndent('  ').convert(data);
    await f.writeAsString(encoded, flush: true);
    _cache = data;
  }

  /// Guarda o actualiza la traducción para [productId] y [locale].
  Future<void> saveTranslation({
    required String productId,
    required String locale,
    required String title,
    required String description,
    String? authorId,
    String? originalLocale,
    DateTime? createdAt,
  }) async {
    final all = await _readAll();
    final prod = Map<String, dynamic>.from(all[productId] ?? {});
    final translations = Map<String, dynamic>.from(prod['translations'] ?? {});
    translations[locale] = {'title': title, 'description': description};

    // Preserve existing metadata if present
    final existingMeta = Map<String, dynamic>.from(prod['meta'] ?? {});
    final meta = <String, dynamic>{
      'originalLocale': existingMeta['originalLocale'] ?? originalLocale ?? locale,
      'authorId': existingMeta['authorId'] ?? authorId ?? 'anonymous',
      'createdAt': existingMeta['createdAt'] ?? (createdAt?.toIso8601String() ?? DateTime.now().toIso8601String()),
    };

    all[productId] = {
      'translations': translations,
      'meta': meta,
      'updatedAt': DateTime.now().toIso8601String(),
    };
    await _writeAll(all);
  }

  /// Obtiene la traducción para [productId] y [locale].
  /// Devuelve null si no existe.
  Future<Map<String, String>?> getTranslation({
    required String productId,
    required String locale,
  }) async {
    final all = await _readAll();
    final prod = all[productId];
    if (prod == null) return null;
    final translations = Map<String, dynamic>.from(prod['translations'] ?? {});
    final t = translations[locale];
    if (t == null) return null;
    return {
      'title': t['title']?.toString() ?? '',
      'description': t['description']?.toString() ?? '',
    };
  }

  /// Obtiene todas las traducciones disponibles para un producto.
  /// Devuelve mapa locale -> {title, description}
  Future<Map<String, Map<String, String>>> getAllTranslationsForProduct(String productId) async {
    final all = await _readAll();
    final prod = all[productId];
    if (prod == null) return {};
    final translations = Map<String, dynamic>.from(prod['translations'] ?? {});
    final result = <String, Map<String, String>>{};
    translations.forEach((locale, value) {
      final v = Map<String, dynamic>.from(value ?? {});
      result[locale] = {
        'title': v['title']?.toString() ?? '',
        'description': v['description']?.toString() ?? '',
      };
    });
    return result;
  }

  /// Elimina todas las traducciones asociadas a [productId].
  Future<void> removeProduct(String productId) async {
    final all = await _readAll();
    if (all.containsKey(productId)) {
      all.remove(productId);
      await _writeAll(all);
    }
  }

  /// Lista los productIds almacenados.
  Future<List<String>> listProductIds() async {
    final all = await _readAll();
    return all.keys.toList();
  }

  /// Borrar todo (útil para tests o reset).
  Future<void> clearAll() async {
    await _writeAll({});
  }
}

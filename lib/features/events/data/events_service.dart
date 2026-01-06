import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../core/di/injection_container.dart' as di;
import '../../../core/network/api_config.dart';
import '../../authentication/data/datasources/auth_local_data_source.dart';
import '../domain/entities/event.dart';

class EventsService {
  EventsService();

  static const String endpoint = '/api/external/events';

  Future<String?> _getToken() async {
    try {
      final localDataSource = di.sl<AuthLocalDataSource>();
      final tokenModel = await localDataSource.getCachedToken();
      return tokenModel?.token;
    } catch (e) {
      debugPrint('Error getting token: $e');
      return null;
    }
  }

  Future<List<Event>> getEvents({
    int page = 1,
    int limit = 10,
    String? keyword,
  }) async {
    try {
      final token = await _getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final url = Uri.parse(
        '${ApiConfig.baseUrl}$endpoint'
        '?page=$page&limit=$limit${keyword != null ? '&keyword=$keyword' : ''}',
      );

      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        debugPrint('✅ Events fetched successfully');
        debugPrint('Response: ${response.body}');

        // Handle pagination response
        if (jsonData is Map && jsonData.containsKey('data')) {
          final eventsList = (jsonData['data'] as List)
              .map((e) => Event.fromJson(e as Map<String, dynamic>))
              .toList();
          return eventsList;
        } else if (jsonData is List) {
          return (jsonData)
              .map((e) => Event.fromJson(e as Map<String, dynamic>))
              .toList();
        }
        return [];
      } else {
        throw Exception('Failed to load events: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error fetching events: $e');
      rethrow;
    }
  }

  Future<Event> getEventByName(String eventName) async {
    try {
      final token = await _getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final url = Uri.parse('${ApiConfig.baseUrl}$endpoint/$eventName');

      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        debugPrint('✅ Event fetched successfully');
        return Event.fromJson(jsonData as Map<String, dynamic>);
      } else if (response.statusCode == 404) {
        throw Exception('Event not found');
      } else {
        throw Exception('Failed to load event: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error fetching event: $e');
      rethrow;
    }
  }

  Future<Event> createEvent({
    required String name,
    required String description,
    required DateTime startDate,
    required DateTime endDate,
    required String address,
    required double lat,
    required double lon,
    String? image,
  }) async {
    try {
      final token = await _getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final url = Uri.parse('${ApiConfig.baseUrl}$endpoint');

      // Normalizar campos que suelen causar colisiones o errores por espacios
      final normalizedName = name.trim();
      final normalizedAddress = address.trim();

      final body = jsonEncode({
        'name': normalizedName,
        'description': description,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'address': normalizedAddress,
        'lat': lat,
        'lon': lon,
        if (image != null) 'image': image,
      });
      
      // Remove imageUrl references - using 'image' as per Swagger

      debugPrint('📤 Creating event with body: $body');

      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: body,
      );

      debugPrint('📥 createEvent status: ${response.statusCode}');
      if (response.statusCode == 201) {
        final jsonData = jsonDecode(response.body);
        debugPrint('✅ Event created successfully');
        return Event.fromJson(jsonData as Map<String, dynamic>);
      } else if (response.statusCode == 403) {
        debugPrint('🚫 createEvent forbidden. Body: ${response.body}');
        throw Exception('Only administrators can create events');
      } else {
        debugPrint('Error response: ${response.body}');
        // Intentar detectar error de duplicado (código único) para dar un mensaje claro
        try {
          final err = jsonDecode(response.body);
          final msg = (err is Map && err['error'] is String)
              ? (err['error'] as String)
              : (err is Map && err['message'] is String)
                  ? (err['message'] as String)
                  : response.body;
          if (msg.contains('UNIQUE constraint failed') || msg.contains('IntegrityError')) {
            throw Exception('Event already exists (duplicate code). Try another name.');
          }
        } catch (_) {
          // Ignorar si no es JSON válido; seguiremos con el error genérico
        }
        throw Exception('Failed to create event: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error creating event: $e');
      rethrow;
    }
  }

  Future<Event> updateEvent({
    required String eventName,
    String? name,
    String? description,
    DateTime? startDate,
    DateTime? endDate,
    String? address,
    double? lat,
    double? lon,
    String? image,
  }) async {
    try {
      final token = await _getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final url = Uri.parse('${ApiConfig.baseUrl}$endpoint/$eventName');

      final Map<String, dynamic> bodyData = {};
      if (name != null) bodyData['name'] = name;
      if (description != null) bodyData['description'] = description;
      if (startDate != null) bodyData['startDate'] = startDate.toIso8601String();
      if (endDate != null) bodyData['endDate'] = endDate.toIso8601String();
      if (address != null) bodyData['address'] = address;
      if (lat != null) bodyData['lat'] = lat;
      if (lon != null) bodyData['lon'] = lon;
      if (image != null) bodyData['image'] = image;

      final body = jsonEncode(bodyData);
      debugPrint('📤 Updating event with body: $body');

      final response = await http.put(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: body,
      );

      debugPrint('📥 updateEvent status: ${response.statusCode}');
      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        debugPrint('✅ Event updated successfully');
        return Event.fromJson(jsonData as Map<String, dynamic>);
      } else if (response.statusCode == 403) {
        debugPrint('🚫 updateEvent forbidden. Body: ${response.body}');
        throw Exception('Only administrators can update events');
      } else if (response.statusCode == 404) {
        throw Exception('Event not found');
      } else {
        debugPrint('Error response: ${response.body}');
        throw Exception('Failed to update event: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error updating event: $e');
      rethrow;
    }
  }

  Future<void> deleteEvent(String eventName) async {
    try {
      final token = await _getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final url = Uri.parse('${ApiConfig.baseUrl}$endpoint/$eventName');

      final response = await http.delete(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      debugPrint('📥 deleteEvent status: ${response.statusCode}');
      if (response.statusCode == 200) {
        debugPrint('✅ Event deleted successfully');
      } else if (response.statusCode == 403) {
        debugPrint('🚫 deleteEvent forbidden. Body: ${response.body}');
        throw Exception('Only administrators can delete events');
      } else if (response.statusCode == 500) {
        throw Exception('Event not found or error deleting');
      } else {
        debugPrint('Error response: ${response.body}');
        throw Exception('Failed to delete event: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error deleting event: $e');
      rethrow;
    }
  }
}

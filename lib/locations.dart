import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:json_annotation/json_annotation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

part 'locations.g.dart';

final String? apiIP = dotenv.env['apiIP'];

final String apiURI = 'http://$apiIP:3001/api/recycling-points';

@JsonSerializable()
class LatLng {
  LatLng({
    required this.lat,
    required this.lng,
  });

  factory LatLng.fromJson(Map<String, dynamic> json) => _$LatLngFromJson(json);
  Map<String, dynamic> toJson() => _$LatLngToJson(this);

  final double lat;
  final double lng;
}

@JsonSerializable()
class RecyclingPoint {
  RecyclingPoint({
    required this.recycling_point_id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.equipment_type,
    required this.schedule,
  });

  factory RecyclingPoint.fromJson(Map<String, dynamic> json) => _$RecyclingPointFromJson(json);
  Map<String, dynamic> toJson() => _$RecyclingPointToJson(this);

  final String recycling_point_id;

  final String name;

  @JsonKey(fromJson: _toDouble)
  final double longitude;

  @JsonKey(fromJson: _toDouble)
  final double latitude;

  final String? equipment_type;

  final String? schedule;

  static double _toDouble(dynamic value) => double.parse(value.toString());
}


Future<List<RecyclingPoint>> getRecyclingPoints(String region) async {
  final uri = Uri.parse('$apiURI/$region');
    
  try {
    final response = await http.get(
      uri,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        return (data['data'] as List)
            .map((json) => RecyclingPoint.fromJson(json))
            .toList();
      }
    } else if (response.statusCode == 404) {
      throw Exception('Región no soportada');
    } else if (response.statusCode == 503) {
      throw Exception('Servicio temporalmente no disponible');
    }
  } catch (e) {
    print('❌ Error en GET: $e');
    rethrow;
  }

  throw Exception('Error al obtener puntos de reciclaje');
}

Future<List<RecyclingPoint>> searchRecyclingPoints(String region, String name) async {
  final uri = Uri.parse('$apiURI/$region?name=$name');
    
  try {
    final response = await http.get(
      uri,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        return (data['data'] as List)
            .map((json) => RecyclingPoint.fromJson(json))
            .toList();
      }
    } else if (response.statusCode == 404) {
      throw Exception('Región no soportada');
    } else if (response.statusCode == 503) {
      throw Exception('Servicio temporalmente no disponible');
    }
  } catch (e) {
    print('❌ Error en búsqueda: $e');
    rethrow;
  }

  throw Exception('Error al buscar puntos de reciclaje');
}
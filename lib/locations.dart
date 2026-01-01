import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:json_annotation/json_annotation.dart';
import 'core/di/injection_container.dart' as di;
import 'core/network/api_config.dart';
import 'core/utils/logger.dart';
import 'features/authentication/data/datasources/auth_local_data_source.dart';

part 'locations.g.dart';

final String apiURI = ApiConfig.apiRecyclingPoints;

// Helper para obtener cabeceras con token
Future<Map<String, String>> _getAuthHeaders() async {
  final headers = {'Content-Type': 'application/json'};
  try {
    final localDataSource = di.sl<AuthLocalDataSource>();
    final tokenModel = await localDataSource.getCachedToken();
    if (tokenModel != null) {
      headers['Authorization'] = 'Bearer ${tokenModel.token}';
    }
  } catch (e) {
    logger.w('No se pudo obtener el token para la petición: $e');
  }
  return headers;
}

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
    this.api_location,
    this.distance_km,
    this.timetable,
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
  
  final String? api_location;
  
  // Mutable para poder calcular distancia después de cargar
  double? distance_km;
  
  final List<Timetable>? timetable;

  static double _toDouble(dynamic value) => double.parse(value.toString());
}

@JsonSerializable()
class Timetable {
  Timetable({
    this.open_time,
    this.end_time,
  });

  factory Timetable.fromJson(Map<String, dynamic> json) => _$TimetableFromJson(json);
  Map<String, dynamic> toJson() => _$TimetableToJson(this);

  final String? open_time;
  final String? end_time;
}


Future<List<RecyclingPoint>> getRecyclingPoints(String region) async {
  final uri = Uri.parse('$apiURI/$region');
    
  try {
    final response = await http.get(
      uri,
      headers: await _getAuthHeaders(),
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
    logger.e('❌ Error en GET: $e');
    rethrow;
  }

  throw Exception('Error al obtener puntos de reciclaje');
}

// Función unificada para obtener puntos con múltiples filtros
Future<List<RecyclingPoint>> getRecyclingPointsFiltered(
  String region, {
  List<String>? wasteTypes,
  List<String>? equipmentTypes,
  String? searchName,
  bool? isOpenNow,
  DateTime? openAt,
}) async {
  try {
    List<RecyclingPoint> allPoints = [];
    
    // Caso 1: Si hay wasteTypes, hacer una llamada por cada uno
    if (wasteTypes != null && wasteTypes.isNotEmpty) {
      for (final String wasteType in wasteTypes) {
        final points = await _getSingleQuery(
          region,
          wasteType: wasteType,
          searchName: searchName,
          isOpenNow: isOpenNow,
          openAt: openAt,
        );
        allPoints.addAll(points);
      }
    }
    // Caso 2: Si hay equipmentTypes (y no wasteTypes), hacer una llamada por cada uno
    else if (equipmentTypes != null && equipmentTypes.isNotEmpty) {
      for (final String equipmentType in equipmentTypes) {
        final points = await _getSingleQuery(
          region,
          equipmentType: equipmentType,
          searchName: searchName,
          isOpenNow: isOpenNow,
          openAt: openAt,
        );
        allPoints.addAll(points);
      }
    }
    // Caso 3: Solo otros filtros (nombre, horario)
    else {
      allPoints = await _getSingleQuery(
        region,
        searchName: searchName,
        isOpenNow: isOpenNow,
        openAt: openAt,
      );
    }
    
    // Eliminar duplicados basándose en el ID
    final uniquePoints = <String, RecyclingPoint>{};
    for (final point in allPoints) {
      uniquePoints[point.recycling_point_id] = point;
    }
    
    return uniquePoints.values.toList();
  } catch (e) {
    print('❌ Error obteniendo puntos filtrados: $e');
    rethrow;
  }
}

// Función auxiliar para hacer una sola query con los parámetros dados
Future<List<RecyclingPoint>> _getSingleQuery(
  String region, {
  String? wasteType,
  String? equipmentType,
  String? searchName,
  bool? isOpenNow,
  DateTime? openAt,
}) async {
  // Construir query parameters
  final params = <String, String>{};
  
  if (wasteType != null) params['wasteType'] = wasteType;
  if (equipmentType != null) params['equipment_type'] = equipmentType;
  if (searchName != null) params['name'] = searchName;
  if (isOpenNow == true) params['isOpenNow'] = 'true';
  if (openAt != null) params['openAt'] = openAt.toUtc().toIso8601String();
  
  final uri = Uri.parse('$apiURI/$region').replace(queryParameters: params);
  
  try {
    final response = await http.get(
      uri,
      headers: await _getAuthHeaders(),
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
    print('❌ Error en query: $e');
    rethrow;
  }

  return [];
}
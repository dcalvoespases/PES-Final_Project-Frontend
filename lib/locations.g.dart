// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'locations.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LatLng _$LatLngFromJson(Map<String, dynamic> json) => LatLng(
  lat: (json['lat'] as num).toDouble(),
  lng: (json['lng'] as num).toDouble(),
);

Map<String, dynamic> _$LatLngToJson(LatLng instance) => <String, dynamic>{
  'lat': instance.lat,
  'lng': instance.lng,
};

RecyclingPoint _$RecyclingPointFromJson(Map<String, dynamic> json) =>
    RecyclingPoint(
      recycling_point_id: json['recycling_point_id'] as String,
      name: json['name'] as String,
      latitude: RecyclingPoint._toDouble(json['latitude']),
      longitude: RecyclingPoint._toDouble(json['longitude']),
      equipment_type: json['equipment_type'] as String?,
      schedule: json['schedule'] as String?,
    );

Map<String, dynamic> _$RecyclingPointToJson(RecyclingPoint instance) =>
    <String, dynamic>{
      'recycling_point_id': instance.recycling_point_id,
      'name': instance.name,
      'longitude': instance.longitude,
      'latitude': instance.latitude,
      'equipment_type': instance.equipment_type,
      'schedule': instance.schedule,
    };

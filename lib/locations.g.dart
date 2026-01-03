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
      api_location: json['api_location'] as String?,
      distance_km: (json['distance_km'] as num?)?.toDouble(),
      timetable: (json['timetable'] as List<dynamic>?)
          ?.map((e) => Timetable.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$RecyclingPointToJson(RecyclingPoint instance) =>
    <String, dynamic>{
      'recycling_point_id': instance.recycling_point_id,
      'name': instance.name,
      'longitude': instance.longitude,
      'latitude': instance.latitude,
      'equipment_type': instance.equipment_type,
      'schedule': instance.schedule,
      'api_location': instance.api_location,
      'distance_km': instance.distance_km,
      'timetable': instance.timetable,
    };

Timetable _$TimetableFromJson(Map<String, dynamic> json) => Timetable(
  open_time: json['open_time'] as String?,
  end_time: json['end_time'] as String?,
);

Map<String, dynamic> _$TimetableToJson(Timetable instance) => <String, dynamic>{
  'open_time': instance.open_time,
  'end_time': instance.end_time,
};

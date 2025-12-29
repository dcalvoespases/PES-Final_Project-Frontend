import 'dart:convert';
import 'package:http/http.dart' as http;
import 'EcoSite.dart';
import 'site_schedule.dart';
import 'time_range.dart';

class GoogleMapsService {
  final String apiKey;

  GoogleMapsService({required this.apiKey});

  Future<EcoSite?> getEcoSite(String placeId) async {
    final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&fields=name,formatted_address,formatted_phone_number,website,geometry,opening_hours&key=$apiKey');

    final response = await http.get(url);
    if (response.statusCode != 200) return null;

    final data = jsonDecode(response.body)['result'];
    if (data == null) return null;

    // Extraer horario (si existe)
    final List<TimeRange?> schedule = List.filled(7, null);

    if (data['opening_hours'] != null && data['opening_hours']['periods'] != null) {
      for (final period in data['opening_hours']['periods']) {
        final int openDay = period['open']['day']; // 0=domingo
        final int openHour = period['open']['hour'];
        final int openMinute = period['open']['minute'] ?? 0;
        final int closeHour = period['close']?['hour'] ?? openHour;
        final int closeMinute = period['close']?['minute'] ?? 0;

        // Ajuste para que nuestro índice lunes=0 ... domingo=6
        final int index = (openDay + 6) % 7;
        schedule[index] = TimeRange(
            startHour: openHour,
            startMinute: openMinute,
            endHour: closeHour,
            endMinute: closeMinute);
      }
    }

    return EcoSite(
      id: placeId,
      name: data['name'] ?? '',
      address: data['formatted_address'] ?? '',
      phone: data['formatted_phone_number'] ?? '',
      website: data['website'] ?? '',
      schedule: SiteSchedule(dailyHours: schedule),
      latitude: data['geometry']['location']['lat'],
      longitude: data['geometry']['location']['lng'],
    );
  }
}

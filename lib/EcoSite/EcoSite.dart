import 'site_schedule.dart';

class EcoSite {
  final String id;
  final String name;
  final String address;
  final String phone;
  final String website;
  final SiteSchedule schedule;
  final double latitude;
  final double longitude;
  final String? type;

  EcoSite({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
    required this.website,
    required this.schedule,
    required this.latitude,
    required this.longitude,
    this.type,
  });

  bool isOpenNow() => schedule.isOpenNow();

  @override
  String toString() {
      return '''
$name ($id)
Dirección   : $address
Teléfono    : $phone
Web         : $website
Horario     :
$schedule
Abierto ahora: ${isOpenNow() ? "Sí" : "No"}
Ubicación   : ($latitude, $longitude)
Tipo        : ${type ?? "Desconocido"}
''';
  }
}

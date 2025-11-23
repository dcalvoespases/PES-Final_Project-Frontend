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
  @override
  String toString() => toLocalizedString();

  /// Devuelve la representación textual usando los atributos del objeto
  /// de localización pasado (por ejemplo la clase generada en lib/l10-n).
  /// Si no se pasa ningún objeto de localización se usan etiquetas por defecto en español.
  String toLocalizedString([dynamic l10n]) {
    final nameLabel = l10n?.labelName ?? 'Nombre';
    final addressLabel = l10n?.labelAddress ?? 'Dirección';
    final phoneLabel = l10n?.labelPhone ?? 'Teléfono';
    final websiteLabel = l10n?.websiteLabel ?? 'Web';
    final scheduleLabel = l10n?.schedule ?? 'Horario';
    final openNowLabel = l10n?.openNow ?? 'Abierto ahora';
    final locationLabel = l10n?.locationLabel ?? 'Ubicación';
    final typeLabel = l10n?.typeSite ?? 'Tipo';
    final yesText = l10n?.yesLabel ?? 'Sí';
    final noText = 'No';
    final unknownText = l10n?.unknownLabel ?? 'Desconocido';

    return '''
$name ($id)
$addressLabel : $address
$phoneLabel   : $phone
$websiteLabel : $website
$scheduleLabel :
$schedule
$openNowLabel : ${isOpenNow() ? yesText : noText}
$locationLabel: ($latitude, $longitude)
$typeLabel    : ${type ?? unknownText}
''';
  }
}

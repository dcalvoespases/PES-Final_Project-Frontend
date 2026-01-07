import 'package:flutter/widgets.dart';

import '../l10n/app_localizations.dart';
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

  /// Devuelve la representación textual usando traducciones
  String toLocalizedString(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return '''
${l10n.labelName} : $name ($id)
${l10n.labelAddress} : $address
${l10n.labelPhone}   : $phone
${l10n.websiteLabel} : $website
${l10n.schedule} :
${schedule.toLocalizedString(context)}
${l10n.openNow} : ${isOpenNow() ? l10n.yesLabel : 'No'}
${l10n.locationLabel}: ($latitude, $longitude)
${l10n.typeSite}    : ${type ?? l10n.uknownLabel}
''';
  }
}

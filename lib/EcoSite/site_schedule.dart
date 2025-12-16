import 'package:flutter/widgets.dart';

import '../l10n/app_localizations.dart';
import 'time_range.dart';

class SiteSchedule {
  final List<TimeRange?> dailyHours;

  SiteSchedule({required List<TimeRange?> dailyHours})
      : assert(dailyHours.length == 7, 'Debe haber 7 elementos, uno por día'),
        dailyHours = dailyHours;

  bool isOpenNow() {
    final now = DateTime.now();
    final index = now.weekday - 1; // lunes = 0 ... domingo = 6
    final todayRange = dailyHours[index];
    if (todayRange == null) return false;
    return todayRange.isNow();
  }

  /// Representación textual usando traducciones
  String toLocalizedString(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final days = [
      l10n.monday,
      l10n.tuesday,
      l10n.wednesday,
      l10n.thursday,
      l10n.friday,
      l10n.saturday,
      l10n.sunday,
    ];

    final buffer = StringBuffer();
    for (int i = 0; i < 7; i++) {
      buffer.writeln(
        '${days[i]}: ${dailyHours[i]?.toString() ?? l10n.closed}',
      );
    }
    return buffer.toString();
  }
}

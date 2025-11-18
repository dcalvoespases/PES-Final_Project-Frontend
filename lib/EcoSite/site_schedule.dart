import 'time_range.dart';

class SiteSchedule {
  final List<TimeRange?> dailyHours;

  SiteSchedule({required List<TimeRange?> dailyHours})
      : assert(dailyHours.length == 7, 'Debe haber 7 elementos, uno por día'),
        dailyHours = dailyHours;

  bool isOpenNow() {
    final now = DateTime.now();
    // DateTime.weekday: lunes = 1 ... domingo = 7
    final index = now.weekday - 1;
    final todayRange = dailyHours[index];
    if (todayRange == null) return false;
    return todayRange.isNow();
  }

  @override
  String toString() {
    const days = ['Lun','Mar','Mié','Jue','Vie','Sáb','Dom'];
    String result = '';
    for (int i = 0; i < 7; i++) {
      result += '${days[i]}: ${dailyHours[i]?.toString() ?? "Cerrado"}\n';
    }
    return result;
  }
}

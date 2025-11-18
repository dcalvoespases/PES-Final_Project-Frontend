class TimeRange {
  final int startHour;
  final int startMinute;
  final int endHour;
  final int endMinute;

  TimeRange({
    required this.startHour,
    required this.startMinute,
    required this.endHour,
    required this.endMinute,
  });

  bool isNow() {
    final now = DateTime.now();
    final start = Duration(hours: startHour, minutes: startMinute);
    final end = Duration(hours: endHour, minutes: endMinute);
    final current = Duration(hours: now.hour, minutes: now.minute);

    if (start <= end) {
      return current >= start && current < end;
    } else {
      // Caso rango que cruza medianoche
      return current >= start || current < end;
    }
  }

  @override
  String toString() {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return '${twoDigits(startHour)}:${twoDigits(startMinute)} - ${twoDigits(endHour)}:${twoDigits(endMinute)}';
  }
}

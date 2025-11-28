// lib/features/eco_scanner/domain/entities/waste_detection.dart

class WasteDetection {
  final bool hasWaste;
  final double confidence;
  final int count;
  final List<WasteItem> items;

  WasteDetection({
    required this.hasWaste,
    required this.confidence,
    required this.count,
    required this.items,
  });
}

class WasteItem {
  final int classId;
  final String className;
  final double confidence;
  final List<int> bbox; // [x1, y1, x2, y2]

  WasteItem({
    required this.classId,
    required this.className,
    required this.confidence,
    required this.bbox,
  });
}

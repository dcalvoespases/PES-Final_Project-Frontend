class WasteItem {
  final int? clazz;
  final String? className;
  final double? confidence;
  final List<int>? bbox;

  WasteItem({this.clazz, this.className, this.confidence, this.bbox});

  factory WasteItem.fromJson(Map<String, dynamic> json) {
    return WasteItem(
      clazz: json['class'] is int ? json['class'] as int : null,
      className: json['class_name'] as String?,
      confidence: (json['confidence'] is num) ? (json['confidence'] as num).toDouble() : null,
      bbox: (json['bbox'] as List<dynamic>?)?.map((e) => (e as num).toInt()).toList(),
    );
  }
}

class WasteDetectionResponse {
  final bool hasWaste;
  final double? confidence;
  final int count;
  final List<WasteItem> items;

  WasteDetectionResponse({required this.hasWaste, this.confidence, required this.count, required this.items});

  factory WasteDetectionResponse.fromJson(Map<String, dynamic> json) {
    final payload = json['data'] ?? json;
    return WasteDetectionResponse(
      hasWaste: payload['hasWaste'] == true,
      confidence: (payload['confidence'] is num) ? (payload['confidence'] as num).toDouble() : null,
      count: payload['count'] is int ? payload['count'] as int : (payload['count'] is num ? (payload['count'] as num).toInt() : 0),
      items: (payload['items'] as List<dynamic>?)?.map((e) => WasteItem.fromJson(e as Map<String, dynamic>)).toList() ?? [],
    );
  }
}

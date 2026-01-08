class Event {
  final String id;
  final String codi;
  final String name;
  final String description;
  final String? tags;
  final DateTime startDate;
  final DateTime endDate;

  Event({
    required this.id,
    required this.codi,
    required this.name,
    required this.description,
    this.tags,
    required this.startDate,
    required this.endDate,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'] as String? ?? '',
      codi: json['codi'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      tags: json['tags'] as String?,
      startDate: DateTime.tryParse(json['startDate'] as String? ?? '') ?? DateTime.now(),
      endDate: DateTime.tryParse(json['endDate'] as String? ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'codi': codi,
      'name': name,
      'description': description,
      'tags': tags,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
    };
  }

  Event copyWith({
    String? id,
    String? codi,
    String? name,
    String? description,
    String? tags,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return Event(
      id: id ?? this.id,
      codi: codi ?? this.codi,
      name: name ?? this.name,
      description: description ?? this.description,
      tags: tags ?? this.tags,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
    );
  }
}

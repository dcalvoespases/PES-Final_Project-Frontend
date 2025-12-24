import '../../domain/entities/ecopoint_action.dart';

class EcoPointActionModel extends EcoPointAction {
  const EcoPointActionModel({
    String? id,
    required String type,
    required String description,
    String? location,
    required DateTime date,
    String? imageUrl,
    bool validated = false,
    int? pointsAwarded,
  }) : super(
          id: id,
          type: type,
          description: description,
          location: location,
          date: date,
          imageUrl: imageUrl,
          validated: validated,
          pointsAwarded: pointsAwarded,
        );

  factory EcoPointActionModel.fromJson(Map<String, dynamic> json) {
    return EcoPointActionModel(
      id: json['id'],
      type: json['type'],
      description: json['description'],
      location: json['location'],
      date: DateTime.parse(json['date']),
      imageUrl: json['imageUrl'] ?? json['image_url'],
      validated: json['validated'] ?? false,
      pointsAwarded: json['pointsAwarded'] ?? json['points_awarded'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'type': type,
      'description': description,
      if (location != null) 'location': location,
      'date': date.toIso8601String(),
      if (imageUrl != null) 'imageUrl': imageUrl,
      'validated': validated,
      if (pointsAwarded != null) 'pointsAwarded': pointsAwarded,
    };
  }

  factory EcoPointActionModel.fromEntity(EcoPointAction action) {
    return EcoPointActionModel(
      id: action.id,
      type: action.type,
      description: action.description,
      location: action.location,
      date: action.date,
      imageUrl: action.imageUrl,
      validated: action.validated,
      pointsAwarded: action.pointsAwarded,
    );
  }
}

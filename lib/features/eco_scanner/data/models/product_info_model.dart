import '../../domain/entities/product_info.dart';

/// Modelo de datos para ProductInfo
class ProductInfoModel extends ProductInfo {
  const ProductInfoModel({
    required super.id,
    required super.name,
    super.brand,
    super.category,
    super.imageUrl,
    super.description,
    required super.containerType,
    super.recyclingInfo,
    required super.isRecyclable,
    super.ecoPoints,
  });

  /// Crear desde JSON (respuesta del backend)
  factory ProductInfoModel.fromJson(Map<String, dynamic> json) {
    return ProductInfoModel(
      id: json['id'] as String,
      name: json['name'] as String,
      brand: json['brand'] as String?,
      category: json['category'] as String?,
      imageUrl: json['imageUrl'] as String?,
      description: json['description'] as String?,
      containerType: json['containerType'] as String,
      recyclingInfo: json['recyclingInfo'] != null
          ? RecyclingInfoModel.fromJson(json['recyclingInfo'] as Map<String, dynamic>)
          : null,
      isRecyclable: json['isRecyclable'] as bool? ?? true,
      ecoPoints: json['ecoPoints'] as int?,
    );
  }

  /// Convertir a JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'brand': brand,
      'category': category,
      'imageUrl': imageUrl,
      'description': description,
      'containerType': containerType,
      'recyclingInfo': recyclingInfo != null
          ? RecyclingInfoModel.fromEntity(recyclingInfo!).toJson()
          : null,
      'isRecyclable': isRecyclable,
      'ecoPoints': ecoPoints,
    };
  }
}

/// Modelo para RecyclingInfo
class RecyclingInfoModel extends RecyclingInfo {
  const RecyclingInfoModel({
    required super.material,
    super.instructions,
    super.additionalInfo,
  });

  factory RecyclingInfoModel.fromJson(Map<String, dynamic> json) {
    return RecyclingInfoModel(
      material: json['material'] as String,
      instructions: json['instructions'] != null
          ? (json['instructions'] as List<dynamic>).map((e) => e as String).toList()
          : null,
      additionalInfo: json['additionalInfo'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'material': material,
      'instructions': instructions,
      'additionalInfo': additionalInfo,
    };
  }

  factory RecyclingInfoModel.fromEntity(RecyclingInfo entity) {
    return RecyclingInfoModel(
      material: entity.material,
      instructions: entity.instructions,
      additionalInfo: entity.additionalInfo,
    );
  }
}

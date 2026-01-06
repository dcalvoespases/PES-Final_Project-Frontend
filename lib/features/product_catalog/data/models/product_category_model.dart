import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/product_category.dart';

part 'product_category_model.g.dart';

@JsonSerializable()
class ProductCategoryModel extends ProductCategory {
  const ProductCategoryModel({
    required super.id,
    required super.name,
    required super.containerType,
    super.description,
    super.iconUrl,
    super.imageUrl,
    required super.examples,
  });

  factory ProductCategoryModel.fromJson(Map<String, dynamic> json) {
    return ProductCategoryModel(
      id: json['item_id'] as String,
      name: json['name'] as String,
      containerType: json['container_type'] as String,
      description: json['description'] as String?,
      iconUrl: null, // La API no devuelve iconUrl
      imageUrl: json['image_url'] as String?,
      examples: (json['keywords'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => _$ProductCategoryModelToJson(this);

  factory ProductCategoryModel.fromEntity(ProductCategory category) {
    return ProductCategoryModel(
      id: category.id,
      name: category.name,
      containerType: category.containerType,
      description: category.description,
      iconUrl: category.iconUrl,
      imageUrl: category.imageUrl,
      examples: category.examples,
    );
  }
}

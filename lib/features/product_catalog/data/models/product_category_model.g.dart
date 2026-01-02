// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_category_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductCategoryModel _$ProductCategoryModelFromJson(
  Map<String, dynamic> json,
) => ProductCategoryModel(
  id: json['id'] as String,
  name: json['name'] as String,
  containerType: json['containerType'] as String,
  description: json['description'] as String?,
  iconUrl: json['iconUrl'] as String?,
  examples: (json['examples'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
);

Map<String, dynamic> _$ProductCategoryModelToJson(
  ProductCategoryModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'containerType': instance.containerType,
  'description': instance.description,
  'iconUrl': instance.iconUrl,
  'examples': instance.examples,
};

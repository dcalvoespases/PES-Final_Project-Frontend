import 'package:equatable/equatable.dart';

class ProductCategory extends Equatable {
  final String id;
  final String name;
  final String containerType;
  final String? description;
  final String? iconUrl;
  final String? imageUrl;
  final List<String> examples;

  const ProductCategory({
    required this.id,
    required this.name,
    required this.containerType,
    this.description,
    this.iconUrl,
    this.imageUrl,
    required this.examples,
  });

  @override
  List<Object?> get props => [id, name, containerType, description, iconUrl, imageUrl, examples];
}

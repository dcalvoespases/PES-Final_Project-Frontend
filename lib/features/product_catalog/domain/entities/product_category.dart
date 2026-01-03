import 'package:equatable/equatable.dart';

class ProductCategory extends Equatable {
  final String id;
  final String name;
  final String containerType;
  final String? description;
  final String? iconUrl;
  final List<String> examples;

  const ProductCategory({
    required this.id,
    required this.name,
    required this.containerType,
    this.description,
    this.iconUrl,
    required this.examples,
  });

  @override
  List<Object?> get props => [id, name, containerType, description, iconUrl, examples];
}

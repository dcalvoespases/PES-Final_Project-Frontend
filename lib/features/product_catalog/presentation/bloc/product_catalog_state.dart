import 'package:equatable/equatable.dart';

import '../../domain/entities/product_category.dart';

abstract class ProductCatalogState extends Equatable {
  const ProductCatalogState();

  @override
  List<Object?> get props => [];
}

class ProductCatalogInitial extends ProductCatalogState {}

class ProductCatalogLoading extends ProductCatalogState {}

class ProductCatalogLoaded extends ProductCatalogState {
  final List<ProductCategory> categories;
  final String? searchQuery;
  final String? filterContainer;
  final String languageCode;

  const ProductCatalogLoaded({
    required this.categories,
    this.searchQuery,
    this.filterContainer,
    this.languageCode = 'es',
  });

  @override
  List<Object?> get props => [categories, searchQuery, filterContainer, languageCode];

  ProductCatalogLoaded copyWith({
    List<ProductCategory>? categories,
    String? searchQuery,
    String? filterContainer,
    String? languageCode,
  }) {
    return ProductCatalogLoaded(
      categories: categories ?? this.categories,
      searchQuery: searchQuery ?? this.searchQuery,
      filterContainer: filterContainer ?? this.filterContainer,
      languageCode: languageCode ?? this.languageCode,
    );
  }
}

class ProductCatalogError extends ProductCatalogState {
  final String message;

  const ProductCatalogError(this.message);

  @override
  List<Object?> get props => [message];
}

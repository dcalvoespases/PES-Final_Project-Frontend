import 'package:equatable/equatable.dart';

abstract class ProductCatalogEvent extends Equatable {
  const ProductCatalogEvent();

  @override
  List<Object?> get props => [];
}

class LoadCategories extends ProductCatalogEvent {}

class SearchProductsEvent extends ProductCatalogEvent {
  final String query;

  const SearchProductsEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class ClearSearch extends ProductCatalogEvent {}

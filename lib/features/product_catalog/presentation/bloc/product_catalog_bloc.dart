import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/get_categories.dart';
import '../../domain/usecases/search_products.dart';
import 'product_catalog_event.dart';
import 'product_catalog_state.dart';

class ProductCatalogBloc extends Bloc<ProductCatalogEvent, ProductCatalogState> {
  final GetAllProducts getAllProducts;
  final SearchProducts searchProducts;

  ProductCatalogBloc({
    required this.getAllProducts,
    required this.searchProducts,
  }) : super(ProductCatalogInitial()) {
    on<LoadCategories>(_onLoadCategories);
    on<SearchProductsEvent>(_onSearchProducts);
    on<ClearSearch>(_onClearSearch);
  }

  Future<void> _onLoadCategories(
    LoadCategories event,
    Emitter<ProductCatalogState> emit,
  ) async {
    emit(ProductCatalogLoading());

    final result = await getAllProducts(NoParams());

    result.fold(
      (failure) => emit(ProductCatalogError('Error al cargar el catálogo: ${failure.message}')),
      (categories) => emit(ProductCatalogLoaded(categories: categories)),
    );
  }

  Future<void> _onSearchProducts(
    SearchProductsEvent event,
    Emitter<ProductCatalogState> emit,
  ) async {
    emit(ProductCatalogLoading());

    final result = await searchProducts(SearchParams(query: event.query));

    result.fold(
      (failure) => emit(const ProductCatalogError('Error en la búsqueda')),
      (categories) => emit(ProductCatalogLoaded(
        categories: categories,
        searchQuery: event.query,
      )),
    );
  }

  Future<void> _onClearSearch(
    ClearSearch event,
    Emitter<ProductCatalogState> emit,
  ) async {
    add(LoadCategories());
  }
}

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/product_category.dart';
import '../repositories/product_catalog_repository.dart';

class SearchProducts implements UseCase<List<ProductCategory>, SearchParams> {
  final ProductCatalogRepository repository;

  SearchProducts(this.repository);

  @override
  Future<Either<Failure, List<ProductCategory>>> call(SearchParams params) async {
    return await repository.searchProducts(params.query, params.languageCode);
  }
}

class SearchParams extends Equatable {
  final String query;
  final String languageCode;

  const SearchParams({required this.query, this.languageCode = 'es'});

  @override
  List<Object> get props => [query, languageCode];
}

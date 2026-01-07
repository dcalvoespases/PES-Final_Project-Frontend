import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/product_category.dart';
import '../repositories/product_catalog_repository.dart';

class GetAllProducts implements UseCase<List<ProductCategory>, GetAllProductsParams> {
  final ProductCatalogRepository repository;

  GetAllProducts(this.repository);

  @override
  Future<Either<Failure, List<ProductCategory>>> call(GetAllProductsParams params) async {
    return await repository.getAllProducts(params.languageCode);
  }
}

class GetAllProductsParams extends Equatable {
  final String languageCode;

  const GetAllProductsParams({required this.languageCode});

  @override
  List<Object> get props => [languageCode];
}

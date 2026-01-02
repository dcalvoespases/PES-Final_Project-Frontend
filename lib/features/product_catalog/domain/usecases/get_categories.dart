import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/product_category.dart';
import '../repositories/product_catalog_repository.dart';

class GetAllProducts implements UseCase<List<ProductCategory>, NoParams> {
  final ProductCatalogRepository repository;

  GetAllProducts(this.repository);

  @override
  Future<Either<Failure, List<ProductCategory>>> call(NoParams params) async {
    return await repository.getAllProducts();
  }
}

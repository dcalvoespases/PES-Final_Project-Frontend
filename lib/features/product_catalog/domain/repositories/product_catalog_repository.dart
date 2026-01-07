import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/product_category.dart';

abstract class ProductCatalogRepository {
  Future<Either<Failure, List<ProductCategory>>> getAllProducts(String languageCode);
  Future<Either<Failure, List<ProductCategory>>> searchProducts(String query, String languageCode);
}

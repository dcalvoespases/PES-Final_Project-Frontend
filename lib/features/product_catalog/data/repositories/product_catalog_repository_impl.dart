import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/product_category.dart';
import '../../domain/repositories/product_catalog_repository.dart';
import '../datasources/product_catalog_remote_data_source.dart';

class ProductCatalogRepositoryImpl implements ProductCatalogRepository {
  final ProductCatalogRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  ProductCatalogRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<ProductCategory>>> getAllProducts(String languageCode) async {
    if (await networkInfo.isConnected) {
      try {
        final categories = await remoteDataSource.getAllProducts(languageCode);
        return Right(categories);
      } catch (e) {
        return Left(ServerFailure('Error al obtener productos: $e'));
      }
    } else {
      return Left(const NetworkFailure('Sin conexión a internet'));
    }
  }

  @override
  Future<Either<Failure, List<ProductCategory>>> searchProducts(String query, String languageCode) async {
    if (await networkInfo.isConnected) {
      try {
        final categories = await remoteDataSource.searchProducts(query, languageCode);
        return Right(categories);
      } catch (e) {
        return Left(ServerFailure('Error al buscar productos: $e'));
      }
    } else {
      return Left(const NetworkFailure('Sin conexión a internet'));
    }
  }
}

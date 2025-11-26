import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/product_info.dart';
import '../repositories/scanner_repository.dart';

/// UseCase para obtener información de un producto
class GetProductInfoUseCase implements UseCase<ProductInfo, GetProductInfoParams> {
  final ScannerRepository repository;

  GetProductInfoUseCase(this.repository);

  @override
  Future<Either<Failure, ProductInfo>> call(GetProductInfoParams params) async {
    return await repository.getProductInfo(params.barcode);
  }
}

/// Parámetros para obtener información del producto
class GetProductInfoParams extends Equatable {
  final String barcode;

  const GetProductInfoParams({required this.barcode});

  @override
  List<Object?> get props => [barcode];
}

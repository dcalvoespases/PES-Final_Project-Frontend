/// =============================================================================
/// DOMAIN LAYER: Use Case
/// =============================================================================
/// Caso de uso: Obtener lista de productos
/// 
/// ¿Qué va aquí?
/// - Lógica de negocio específica para esta acción
/// - Validaciones antes de llamar al repository
/// - Un UseCase = Una acción de negocio
/// 
/// El método call() permite invocar la clase como función:
/// getProductsUseCase() en lugar de getProductsUseCase.execute()
/// =============================================================================

import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/trader_user.dart';
import '../repositories/traders_repository.dart';

class GetTradersUseCase {
  final TradersRepository repository;

  GetTradersUseCase(this.repository);

  Future<Either<Failure, List<TraderUser>>> call() {
    return repository.getTraders();
  }
}

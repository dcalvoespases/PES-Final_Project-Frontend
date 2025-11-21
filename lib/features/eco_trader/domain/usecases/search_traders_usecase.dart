/// =============================================================================
/// DOMAIN LAYER: Use Case
/// =============================================================================
/// Caso de uso: Buscar productos por texto
/// 
/// Incluye validación de negocio: la búsqueda no puede estar vacía.
/// =============================================================================

import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/trader_user.dart';
import '../repositories/traders_repository.dart';

class SearchTradersUseCase {
  final TradersRepository repository;

  SearchTradersUseCase(this.repository);

  Future<Either<Failure, List<TraderUser>>> call(String query) {
    // Validación de negocio
    if (query.trim().isEmpty) {
      return Future.value(
        Left(ValidationFailure('La búsqueda no puede estar vacía')),
      );
    }
    
    return repository.searchTraders(query);
  }
}

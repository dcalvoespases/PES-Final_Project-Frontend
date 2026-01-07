/// =============================================================================
/// DOMAIN LAYER: Repository Contract (Interface)
/// =============================================================================
/// Define QUÉ operaciones puede hacer el repositorio.
/// NO define CÓMO (la implementación está en data layer).
/// 
/// ¿Por qué Either<Failure, T>?
/// - Left(Failure): error de negocio
/// - Right(T): éxito con datos
/// - Permite manejar errores funcionalmente sin try-catch
/// =============================================================================
library;

import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/trader_user.dart';

abstract class TradersRepository {
  /// Obtener todos los productos disponibles
  Future<Either<Failure, List<TraderUser>>> getTraders();
  
  /// Buscar productos por texto
  Future<Either<Failure, List<TraderUser>>> searchTraders(String query);
}

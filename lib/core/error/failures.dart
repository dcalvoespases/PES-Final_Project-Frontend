/// =============================================================================
/// CORE: Failures
/// =============================================================================
/// Failures para la capa de dominio.
/// Representan errores de negocio (no técnicos).
/// Se usan en Either<Failure, Success> para manejar errores funcionalmente.
/// =============================================================================

import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  
  const Failure(this.message);
  
  @override
  List<Object> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure([String message = 'Error del servidor']) : super(message);
}

class CacheFailure extends Failure {
  const CacheFailure([String message = 'Error de caché']) : super(message);
}

class NetworkFailure extends Failure {
  const NetworkFailure([String message = 'Sin conexión']) : super(message);
}

class ValidationFailure extends Failure {
  const ValidationFailure([String message = 'Datos inválidos']) : super(message);
}

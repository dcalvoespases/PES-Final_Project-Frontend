import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../error/failures.dart';

/// [Type] - Tipo de dato que devuelve el use case
/// [Params] - Parámetros que recibe el use case
abstract class UseCase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

/// Clase para casos de uso sin parámetros
class NoParams extends Equatable {
  @override
  List<Object?> get props => [];
}

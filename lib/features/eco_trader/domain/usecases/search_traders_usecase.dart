import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/trader_user.dart';
import '../repositories/traders_repository.dart';

class SearchTradersUseCase implements UseCase<List<TraderUser>, SearchTradersParams> {
  final TradersRepository repository;

  SearchTradersUseCase(this.repository);

  @override
  Future<Either<Failure, List<TraderUser>>> call(SearchTradersParams params) {
    // Validación de negocio
    if (params.query.trim().isEmpty) {
      return Future.value(
        const Left(ValidationFailure('La búsqueda no puede estar vacía')),
      );
    }
    
    return repository.searchTraders(params.query);
  }
}

// Parámetros
class SearchTradersParams extends Equatable {
  final String query;

  const SearchTradersParams({required this.query});

  @override
  List<Object?> get props => [query];
}

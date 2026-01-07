import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/trader_user.dart';
import '../repositories/traders_repository.dart';

class GetTradersUseCase implements UseCase<List<TraderUser>, NoParams> {
  final TradersRepository repository;

  GetTradersUseCase(this.repository);

  @override
  Future<Either<Failure, List<TraderUser>>> call(NoParams params) {
    return repository.getTraders();
  }
}

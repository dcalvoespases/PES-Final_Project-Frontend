import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/reward.dart';
import '../repositories/rewards_repository.dart';

class GetRewardsUseCase extends UseCase<List<Reward>, NoParams> {
  final RewardsRepository repository;

  GetRewardsUseCase(this.repository);

  @override
  Future<Either<Failure, List<Reward>>> call(NoParams params) {
    return repository.getRewards();
  }
}

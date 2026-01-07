import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/reward.dart';
import '../repositories/rewards_repository.dart';

class GetBoughtRewardsUseCase implements UseCase<List<Reward>, String> {
  final RewardsRepository repository;

  GetBoughtRewardsUseCase(this.repository);

  @override
  Future<Either<Failure, List<Reward>>> call(String userId) async {
    return await repository.getBoughtRewards(userId);
  }
}

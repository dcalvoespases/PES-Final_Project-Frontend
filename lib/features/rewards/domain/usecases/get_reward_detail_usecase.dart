import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/reward.dart';
import '../repositories/rewards_repository.dart';

class GetRewardDetailUseCase extends UseCase<Reward, String> {
  final RewardsRepository repository;

  GetRewardDetailUseCase(this.repository);

  @override
  Future<Either<Failure, Reward>> call(String rewardId) {
    return repository.getRewardDetail(rewardId);
  }
}

import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/rewards_repository.dart';

class BuyRewardUseCase implements UseCase<void, String> {
  final RewardsRepository repository;

  BuyRewardUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(String rewardId) async {
    return await repository.buyReward(rewardId);
  }
}

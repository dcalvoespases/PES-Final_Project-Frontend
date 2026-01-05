import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/reward.dart';
import '../repositories/rewards_repository.dart';

class UpdateRewardAvailabilityUseCase
    extends UseCase<Reward, UpdateRewardAvailabilityParams> {
  final RewardsRepository repository;

  UpdateRewardAvailabilityUseCase(this.repository);

  @override
  Future<Either<Failure, Reward>> call(
    UpdateRewardAvailabilityParams params,
  ) {
    return repository.updateRewardAvailability(
      params.rewardId,
      params.available,
    );
  }
}

class UpdateRewardAvailabilityParams {
  final String rewardId;
  final bool available;

  UpdateRewardAvailabilityParams({
    required this.rewardId,
    required this.available,
  });
}

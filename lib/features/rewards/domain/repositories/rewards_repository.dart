import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/reward.dart';

abstract class RewardsRepository {
  Future<Either<Failure, List<Reward>>> getRewards();
  Future<Either<Failure, Reward>> getRewardDetail(String rewardId);
  Future<Either<Failure, Reward>> updateRewardAvailability(
    String rewardId,
    bool available,
  );
  Future<Either<Failure, void>> buyReward(String rewardId);
  Future<Either<Failure, List<Reward>>> getBoughtRewards(String userId);
}

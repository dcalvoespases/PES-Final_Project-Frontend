import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/reward.dart';

abstract class RewardsRepository {
  Future<Either<Failure, List<Reward>>> getRewards();
  Future<Either<Failure, Reward>> getRewardDetail(String rewardId);
}

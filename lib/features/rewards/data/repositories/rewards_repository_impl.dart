import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/reward.dart';
import '../../domain/repositories/rewards_repository.dart';
import '../datasources/rewards_local_data_source.dart';
import '../datasources/rewards_remote_data_source.dart';

class RewardsRepositoryImpl implements RewardsRepository {
  final RewardsRemoteDataSource remoteDataSource;
  final RewardsLocalDataSource localDataSource;

  RewardsRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, List<Reward>>> getRewards() async {
    try {
      final rewards = await remoteDataSource.getRewards();
      return Right(rewards);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Reward>> getRewardDetail(String rewardId) async {
    try {
      final reward = await remoteDataSource.getRewardDetail(rewardId);
      return Right(reward);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Reward>> updateRewardAvailability(
    String rewardId,
    bool available,
  ) async {
    try {
      final reward = await remoteDataSource.updateRewardAvailability(
        rewardId,
        available,
      );
      return Right(reward);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> buyReward(String rewardId) async {
    try {
      await remoteDataSource.buyReward(rewardId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Reward>>> getBoughtRewards(String userId) async {
    try {
      final rewards = await remoteDataSource.getBoughtRewards(userId);
      return Right(rewards);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}

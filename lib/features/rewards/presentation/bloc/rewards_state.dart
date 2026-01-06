import 'package:equatable/equatable.dart';
import '../../domain/entities/reward.dart';

abstract class RewardsState extends Equatable {
  const RewardsState();

  @override
  List<Object> get props => [];
}

class RewardsInitial extends RewardsState {
  const RewardsInitial();
}

class RewardsLoading extends RewardsState {
  const RewardsLoading();
}

class RewardsLoaded extends RewardsState {
  final List<Reward> rewards;

  const RewardsLoaded(this.rewards);

  @override
  List<Object> get props => [rewards];
}

class RewardDetailLoaded extends RewardsState {
  final Reward reward;

  const RewardDetailLoaded(this.reward);

  @override
  List<Object> get props => [reward];
}

class RewardsError extends RewardsState {
  final String message;

  const RewardsError(this.message);

  @override
  List<Object> get props => [message];
}

class RewardUpdated extends RewardsState {
  final Reward reward;

  const RewardUpdated(this.reward);

  @override
  List<Object> get props => [reward];
}

class RewardDeleted extends RewardsState {
  final String rewardId;

  const RewardDeleted(this.rewardId);

  @override
  List<Object> get props => [rewardId];
}

class RewardAvailabilityUpdated extends RewardsState {
  final Reward reward;

  const RewardAvailabilityUpdated(this.reward);

  @override
  List<Object> get props => [reward];
}

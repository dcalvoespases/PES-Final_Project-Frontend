import 'package:equatable/equatable.dart';

abstract class RewardsEvent extends Equatable {
  const RewardsEvent();

  @override
  List<Object> get props => [];
}

class GetRewardsEvent extends RewardsEvent {
  const GetRewardsEvent();
}

class GetRewardDetailEvent extends RewardsEvent {
  final String rewardId;

  const GetRewardDetailEvent(this.rewardId);

  @override
  List<Object> get props => [rewardId];
}

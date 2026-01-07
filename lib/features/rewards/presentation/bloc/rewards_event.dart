import 'dart:io';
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

class UpdateRewardEvent extends RewardsEvent {
  final String rewardId;
  final String title;
  final String description;
  final String content;
  final int pointsPrice;
  final String? existingImageUrl;
  final File? imageFile;
  final bool removeImage;

  const UpdateRewardEvent({
    required this.rewardId,
    required this.title,
    required this.description,
    required this.content,
    required this.pointsPrice,
    this.existingImageUrl,
    this.imageFile,
    this.removeImage = false,
  });

  @override
  List<Object> get props => [
    rewardId,
    title,
    description,
    content,
    pointsPrice,
    existingImageUrl ?? '',
    imageFile?.path ?? '',
    removeImage,
  ];
}

class DeleteRewardEvent extends RewardsEvent {
  final String rewardId;

  const DeleteRewardEvent(this.rewardId);

  @override
  List<Object> get props => [rewardId];
}

class UpdateRewardAvailabilityEvent extends RewardsEvent {
  final String rewardId;
  final bool available;

  const UpdateRewardAvailabilityEvent({
    required this.rewardId,
    required this.available,
  });

  @override
  List<Object> get props => [rewardId, available];
}

class BuyRewardEvent extends RewardsEvent {
  final String rewardId;

  const BuyRewardEvent(this.rewardId);

  @override
  List<Object> get props => [rewardId];
}

class GetBoughtRewardsEvent extends RewardsEvent {
  final String userId;

  const GetBoughtRewardsEvent(this.userId);

  @override
  List<Object> get props => [userId];
}

class ResetRewardsMemoryEvent extends RewardsEvent {
  const ResetRewardsMemoryEvent();
}

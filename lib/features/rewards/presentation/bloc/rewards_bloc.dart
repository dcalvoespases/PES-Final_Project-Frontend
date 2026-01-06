import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecases/usecase.dart';
import '../../data/rewards_publish_service.dart';
import '../../domain/usecases/get_reward_detail_usecase.dart';
import '../../domain/usecases/get_rewards_usecase.dart';
import '../../domain/usecases/update_reward_availability_usecase.dart';
import 'rewards_event.dart';
import 'rewards_state.dart';

class RewardsBloc extends Bloc<RewardsEvent, RewardsState> {
  final GetRewardsUseCase getRewardsUseCase;
  final GetRewardDetailUseCase getRewardDetailUseCase;
  final UpdateRewardAvailabilityUseCase updateRewardAvailabilityUseCase;
  final RewardsPublishService rewardsPublishService;

  RewardsBloc({
    required this.getRewardsUseCase,
    required this.getRewardDetailUseCase,
    required this.updateRewardAvailabilityUseCase,
    required this.rewardsPublishService,
  }) : super(const RewardsInitial()) {
    on<GetRewardsEvent>(_onGetRewards);
    on<GetRewardDetailEvent>(_onGetRewardDetail);
    on<UpdateRewardEvent>(_onUpdateReward);
    on<DeleteRewardEvent>(_onDeleteReward);
    on<UpdateRewardAvailabilityEvent>(_onUpdateRewardAvailability);
  }

  Future<void> _onGetRewards(
    GetRewardsEvent event,
    Emitter<RewardsState> emit,
  ) async {
    emit(const RewardsLoading());
    final result = await getRewardsUseCase(NoParams());
    result.fold(
      (failure) => emit(RewardsError(failure.message)),
      (rewards) => emit(RewardsLoaded(rewards)),
    );
  }

  Future<void> _onGetRewardDetail(
    GetRewardDetailEvent event,
    Emitter<RewardsState> emit,
  ) async {
    emit(const RewardsLoading());
    final result = await getRewardDetailUseCase(event.rewardId);
    result.fold(
      (failure) => emit(RewardsError(failure.message)),
      (reward) => emit(RewardDetailLoaded(reward)),
    );
  }

  Future<void> _onUpdateReward(
    UpdateRewardEvent event,
    Emitter<RewardsState> emit,
  ) async {
    emit(const RewardsLoading());
    try {
      final updatedReward = await rewardsPublishService.updateReward(
        rewardId: event.rewardId,
        title: event.title,
        description: event.description,
        content: event.content,
        pointsPrice: event.pointsPrice,
        existingImageUrl: event.existingImageUrl,
        imageFile: event.imageFile,
        removeImage: event.removeImage,
      );
      emit(RewardUpdated(updatedReward.toEntity()));
    } catch (e) {
      emit(RewardsError('Error al actualizar recompensa: ${e.toString()}'));
    }
  }

  Future<void> _onDeleteReward(
    DeleteRewardEvent event,
    Emitter<RewardsState> emit,
  ) async {
    emit(const RewardsLoading());
    try {
      await rewardsPublishService.deleteReward(event.rewardId);
      emit(RewardDeleted(event.rewardId));
    } catch (e) {
      emit(RewardsError('Error al eliminar recompensa: ${e.toString()}'));
    }
  }

  Future<void> _onUpdateRewardAvailability(
    UpdateRewardAvailabilityEvent event,
    Emitter<RewardsState> emit,
  ) async {
    emit(const RewardsLoading());
    final result = await updateRewardAvailabilityUseCase(
      UpdateRewardAvailabilityParams(
        rewardId: event.rewardId,
        available: event.available,
      ),
    );
    result.fold(
      (failure) => emit(RewardsError(failure.message)),
      (reward) => emit(RewardAvailabilityUpdated(reward)),
    );
  }
}

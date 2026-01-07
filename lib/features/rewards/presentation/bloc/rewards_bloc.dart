import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecases/usecase.dart';
import '../../data/rewards_publish_service.dart';
import '../../../authentication/data/datasources/auth_local_data_source.dart';
import '../../../authentication/data/models/user_model.dart';
import '../../domain/usecases/buy_reward_usecase.dart';
import '../../domain/usecases/get_bought_rewards_usecase.dart';
import '../../domain/usecases/get_reward_detail_usecase.dart';
import '../../domain/usecases/get_rewards_usecase.dart';
import '../../domain/usecases/update_reward_availability_usecase.dart';
import 'rewards_event.dart';
import 'rewards_state.dart';

class RewardsBloc extends Bloc<RewardsEvent, RewardsState> {
  // Guardamos un historial local de canjes realizados en LA SESIÓN ACTUAL
  // como medida de seguridad contra desincronización de IDs del backend.
  final Set<String> _sessionBoughtIds = {};
  String? _lastUserId;

  final GetRewardsUseCase getRewardsUseCase;
  final GetRewardDetailUseCase getRewardDetailUseCase;
  final UpdateRewardAvailabilityUseCase updateRewardAvailabilityUseCase;
  final RewardsPublishService rewardsPublishService;
  final BuyRewardUseCase buyRewardUseCase;
  final GetBoughtRewardsUseCase getBoughtRewardsUseCase;
  final AuthLocalDataSource authLocalDataSource;

  RewardsBloc({
    required this.getRewardsUseCase,
    required this.getRewardDetailUseCase,
    required this.updateRewardAvailabilityUseCase,
    required this.rewardsPublishService,
    required this.buyRewardUseCase,
    required this.getBoughtRewardsUseCase,
    required this.authLocalDataSource,
  }) : super(const RewardsInitial()) {
    on<GetRewardsEvent>(_onGetRewards);
    on<GetRewardDetailEvent>(_onGetRewardDetail);
    on<UpdateRewardEvent>(_onUpdateReward);
    on<DeleteRewardEvent>(_onDeleteReward);
    on<UpdateRewardAvailabilityEvent>(_onUpdateRewardAvailability);
    on<BuyRewardEvent>(_onBuyReward);
    on<GetBoughtRewardsEvent>(_onGetBoughtRewards);
    on<ResetRewardsMemoryEvent>(_onResetRewardsMemory);
  }

  Future<void> _onResetRewardsMemory(
    ResetRewardsMemoryEvent event,
    Emitter<RewardsState> emit,
  ) async {
    _sessionBoughtIds.clear();
    _lastUserId = null;
    emit(const RewardsInitial());
  }

  Future<void> _onGetRewards(
    GetRewardsEvent event,
    Emitter<RewardsState> emit,
  ) async {
    print('🚀 DEBUG: RewardsBloc._onGetRewards iniciado');
    emit(const RewardsLoading());

    // 1. Obtener todas las recompensas disponibles
    final rewardsResult = await getRewardsUseCase(NoParams());

    // 2. Obtener recompensas ya canjeadas por el usuario
    final user = await authLocalDataSource.getCachedUser();
    final claims = await authLocalDataSource.getBackendTokenClaims();
    
    // Prioridad de ID: claims['uid'] es el Firebase UID que el backend usa como PK
    String effectiveUserId = '';
    
    if (claims != null && claims['uid'] != null) {
      effectiveUserId = claims['uid'].toString();
    } else if (claims != null && claims['id'] != null) {
      effectiveUserId = claims['id'].toString();
    } else if (claims != null && claims['sub'] != null) {
      effectiveUserId = claims['sub'].toString();
    } else if (user is UserModel && user.backendId != null && user.backendId!.isNotEmpty) {
      effectiveUserId = user.backendId!;
    } else {
      effectiveUserId = user?.uid ?? '';
    }

    if (effectiveUserId.isEmpty || effectiveUserId == 'null') {
      print('⚠️ Identificador de usuario no válido ($effectiveUserId).');
      // Aún así cargamos las recompensas base
      rewardsResult.fold(
        (failure) => emit(RewardsError(failure.message)),
        (allRewards) => emit(RewardsLoaded(allRewards, boughtRewardIds: _sessionBoughtIds)),
      );
      return;
    }

    // SI EL USUARIO HA CAMBIADO O ESTÁBAMOS COMO GUEST, LIMPIAMOS LA MEMORIA DE SESIÓN
    if (_lastUserId != null && _lastUserId != effectiveUserId) {
      print('🔄 Usuario cambiado detectado ($_lastUserId -> $effectiveUserId). Limpiando memoria de sesión.');
      _sessionBoughtIds.clear();
    }
    _lastUserId = effectiveUserId;

    print('🔵 Solicitando compras al backend para ID: $effectiveUserId');
    final boughtResult = await getBoughtRewardsUseCase(effectiveUserId);

    rewardsResult.fold(
      (failure) => emit(RewardsError(failure.message)),
      (allRewards) {
        boughtResult.fold(
          (failure) {
            print('⚠️ Backend rechazó la consulta de compras: ${failure.message}');
            // Emitimos las recompensas habituales pero avisamos del posible desajuste
            emit(RewardsLoaded(allRewards, boughtRewardIds: _sessionBoughtIds));
          },
          (boughtRewards) {
            // Mapeo exhaustivo de IDs
            final boughtIds = <String>{};
            
            print('🔍 DEBUG Bloc: Analizando ${boughtRewards.length} recompensas compradas de servidor.');
            // 1. Añadir compras confirmadas por el servidor
            for (var r in boughtRewards) {
              print('   -> Comprada: ID=${r.id}, BackendID=${r.backendRewardId}, Name=${r.name}');
              if (r.id.isNotEmpty && r.id != 'unknown' && r.id != 'null') {
                boughtIds.add(r.id);
              }
              if (r.backendRewardId != null && r.backendRewardId!.isNotEmpty && r.backendRewardId != 'null') {
                boughtIds.add(r.backendRewardId!);
              }
            }
            
            // 2. Añadir compras de esta sesión
            print('🔍 DEBUG Bloc: Añadiendo ${_sessionBoughtIds.length} IDs de memoria de sesión: $_sessionBoughtIds');
            boughtIds.addAll(_sessionBoughtIds);
            
            print('✅ Sincronización completada. Total IDs canjeados bloqueados: ${boughtIds.length}');
            if (boughtIds.isNotEmpty) {
               print('   IDs bloqueados finales: $boughtIds');
            }
            
            emit(RewardsLoaded(
              allRewards,
              boughtRewardIds: boughtIds,
              boughtRewards: boughtRewards,
            ));
          },
        );
      },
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

  Future<void> _onBuyReward(
    BuyRewardEvent event,
    Emitter<RewardsState> emit,
  ) async {
    emit(const RewardsLoading());
    final result = await buyRewardUseCase(event.rewardId);
    result.fold(
      (failure) {
        emit(RewardsError(failure.message));
        // Recargar siempre para asegurar sincronización (especialmente si ya estaba canjeado)
        add(const GetRewardsEvent());
      },
      (_) {
        // Guardar ID en la sesión para evitar re-habilitación accidental antes de refresco
        _sessionBoughtIds.add(event.rewardId);
        
        emit(const RewardBoughtSuccess());
        // Recargar la lista para actualizar el estado de "canjeado"
        add(const GetRewardsEvent());
      },
    );
  }

  Future<void> _onGetBoughtRewards(
    GetBoughtRewardsEvent event,
    Emitter<RewardsState> emit,
  ) async {
    emit(const RewardsLoading());
    final result = await getBoughtRewardsUseCase(event.userId);
    result.fold(
      (failure) => emit(RewardsError(failure.message)),
      (rewards) => emit(BoughtRewardsLoaded(rewards)),
    );
  }
}

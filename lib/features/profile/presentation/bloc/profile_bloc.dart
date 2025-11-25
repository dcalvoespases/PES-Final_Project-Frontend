import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/get_profile.dart';
import '../../domain/usecases/update_language.dart';
import '../../domain/usecases/update_profile.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final GetProfile getProfile;
  final UpdateProfile updateProfile;
  final UpdateLanguage updateLanguage;

  ProfileBloc({
    required this.getProfile,
    required this.updateProfile,
    required this.updateLanguage,
  }) : super(const ProfileInitial()) {
    on<LoadProfileRequested>(_onLoadProfileRequested);
    on<UpdateProfileRequested>(_onUpdateProfileRequested);
    on<UpdateLanguageRequested>(_onUpdateLanguageRequested);
    on<ClearProfileRequested>(_onClearProfileRequested);
  }

  Future<void> _onLoadProfileRequested(
    LoadProfileRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(const ProfileLoading());

    final result = await getProfile(NoParams());

    result.fold(
      (failure) => emit(ProfileError(message: _mapFailureToMessage(failure))),
      (profile) => emit(ProfileLoaded(profile: profile)),
    );
  }

  Future<void> _onUpdateProfileRequested(
    UpdateProfileRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(const ProfileLoading());

    final result = await updateProfile(
      UpdateProfileParams(fields: event.fields),
    );

    result.fold(
      (failure) => emit(ProfileError(message: _mapFailureToMessage(failure))),
      (profile) => emit(ProfileUpdated(profile: profile)),
    );
  }

  Future<void> _onUpdateLanguageRequested(
    UpdateLanguageRequested event,
    Emitter<ProfileState> emit,
  ) async {
    final result = await updateLanguage(
      UpdateLanguageParams(language: event.language),
    );

    result.fold(
      (failure) => emit(ProfileError(message: _mapFailureToMessage(failure))),
      (_) => emit(const LanguageUpdated()),
    );
  }

  Future<void> _onClearProfileRequested(
    ClearProfileRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(const ProfileEmpty());
  }

  String _mapFailureToMessage(Failure failure) {
    if (failure is ServerFailure) {
      return failure.message;
    } else if (failure is NetworkFailure) {
      return 'Sin conexión a internet';
    } else if (failure is AuthenticationFailure) {
      return failure.message.isNotEmpty ? failure.message : 'Sesión expirada. Inicia sesión nuevamente.';
    } else if (failure is CacheFailure) {
      return 'Error al cargar datos locales';
    } else {
      return 'Error desconocido';
    }
  }
}

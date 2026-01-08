import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/logger.dart';
import '../../../authentication/data/datasources/auth_local_data_source.dart';
import '../../domain/entities/profile.dart';
import '../../domain/usecases/get_profile.dart';
import '../../domain/usecases/update_language.dart';
import '../../domain/usecases/update_profile.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final GetProfile getProfileUseCase;
  final UpdateProfile updateProfileUseCase;
  final UpdateLanguage updateLanguageUseCase;
  final AuthLocalDataSource authLocalDataSource;

  ProfileBloc({
    required this.getProfileUseCase,
    required this.updateProfileUseCase,
    required this.updateLanguageUseCase,
    required this.authLocalDataSource,
  }) : super(const ProfileInitial()) {
    on<LoadProfileFromClaimsRequested>(_onLoadProfileFromClaimsRequested);
    on<RevalidateProfileRequested>(_onRevalidateProfileRequested);
    on<UpdateProfileRequested>(_onUpdateProfileRequested);
    on<UpdateLanguageRequested>(_onUpdateLanguageRequested);
    on<ResetProfileRequested>(_onResetProfileRequested);
  }

  /// Cargar perfil desde claims del JWT (inmediato - stale)
  Future<void> _onLoadProfileFromClaimsRequested(
    LoadProfileFromClaimsRequested event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      logger.d('🔵 Cargando perfil desde claims...');
      emit(const ProfileLoading());

      // Verificar si hay token
      final tokenModel = await authLocalDataSource.getCachedToken();
      if (tokenModel == null) {
        print('❌ No hay token disponible');
        emit(const ProfileUnauthenticated());
        return;
      }

      // Verificar si token está expirado
      final isExpiring = await authLocalDataSource.isTokenExpiringSoon();
      if (isExpiring) {
        print('⚠️ Token expirado o expirando');
        emit(const ProfileError(message: 'Token expirado. Por favor, inicia sesión de nuevo.'));
        return;
      }

      // Decodificar JWT para obtener claims
      final claims = await authLocalDataSource.getBackendTokenClaims();
      if (claims == null) {
        print('❌ No se pudieron decodificar las claims');
        emit(const ProfileError(message: 'Error al cargar perfil'));
        return;
      }

      // Crear Profile desde claims
      final profile = Profile(
        id: claims['id'] ?? '',
        email: claims['email'] ?? '',
        name: claims['name'] ?? '',
        surname: claims['surname'],
        username: claims['username'] ?? '',
        language: claims['language'] ?? 'es',
        address: claims['address'],
        phone: claims['phone'],
        birthDate: claims['birth_date'],
        description: claims['description'],
        points: claims['points'] ?? 0,
        role: claims['role'],
        profilePicture: claims['profile_picture'],
      );

      print('✅ Perfil cargado desde claims (stale)');
      emit(ProfileLoaded(profile: profile, isFromClaims: true));

      // En background: revalidar con backend
      add(const RevalidateProfileRequested());
    } catch (e) {
      print('❌ Error cargando perfil: $e');
      emit(ProfileError(message: 'Error al cargar perfil: $e'));
    }
  }

  /// Revalidar perfil con backend (canonical - while-revalidate)
  Future<void> _onRevalidateProfileRequested(
    RevalidateProfileRequested event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      print('🔵 Revalidando perfil con backend...');

      final result = await getProfileUseCase(NoParams());

      result.fold(
        (failure) {
          print('❌ Error revalidando: ${failure.message}');
          // No emitir error, mantener los claims
        },
        (canonicalProfile) {
          print('✅ Perfil revalidado (canonical)');
          emit(ProfileLoaded(profile: canonicalProfile, isFromClaims: false));
        },
      );
    } catch (e) {
      print('❌ Error en revalidación: $e');
      // No emitir error, mantener los claims
    }
  }

  /// Actualizar perfil
  Future<void> _onUpdateProfileRequested(
    UpdateProfileRequested event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      print('🔵 Actualizando perfil...');
      emit(const ProfileUpdating());

      final result = await updateProfileUseCase(
        UpdateProfileParams(fields: event.fields),
      );

      result.fold(
        (failure) => emit(ProfileError(message: failure.message)),
        (updatedProfile) {
          print('✅ Perfil actualizado');
          emit(ProfileUpdated(profile: updatedProfile));
          // Recargar
          add(const LoadProfileFromClaimsRequested());
        },
      );
    } catch (e) {
      print('❌ Error actualizando perfil: $e');
      emit(ProfileError(message: 'Error al actualizar: $e'));
    }
  }

  /// Actualizar idioma
  Future<void> _onUpdateLanguageRequested(
    UpdateLanguageRequested event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      print('🔵 Actualizando idioma a: ${event.language}');

      final result = await updateLanguageUseCase(
        UpdateLanguageParams(language: event.language),
      );

      result.fold(
        (failure) => emit(ProfileError(message: failure.message)),
        (_) {
          print('✅ Idioma actualizado');
          add(const LoadProfileFromClaimsRequested());
        },
      );
    } catch (e) {
      print('❌ Error actualizando idioma: $e');
      emit(ProfileError(message: 'Error al actualizar: $e'));
    }
  }

  /// Resetear estado
  void _onResetProfileRequested(
    ResetProfileRequested event,
    Emitter<ProfileState> emit,
  ) {
    emit(const ProfileInitial());
  }
}

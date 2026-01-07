import 'package:equatable/equatable.dart';
import '../../domain/entities/profile.dart';

abstract class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object?> get props => [];
}

/// Estado inicial
class ProfileInitial extends ProfileState {
  const ProfileInitial();
}

/// Cargando perfil
class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

/// Perfil cargado (desde claims o canonical)
class ProfileLoaded extends ProfileState {
  final Profile profile;
  final bool isFromClaims; // true si es desde JWT claims, false si es canonical

  const ProfileLoaded({
    required this.profile,
    this.isFromClaims = true,
  });

  @override
  List<Object?> get props => [profile, isFromClaims];
}

/// Actualizando perfil
class ProfileUpdating extends ProfileState {
  const ProfileUpdating();
}

/// Perfil actualizado
class ProfileUpdated extends ProfileState {
  final Profile profile;

  const ProfileUpdated({required this.profile});

  @override
  List<Object?> get props => [profile];
}

/// Error
class ProfileError extends ProfileState {
  final String message;

  const ProfileError({required this.message});

  @override
  List<Object?> get props => [message];
}

/// No autenticado
class ProfileUnauthenticated extends ProfileState {
  const ProfileUnauthenticated();
}

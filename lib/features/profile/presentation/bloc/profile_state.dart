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

/// Cargando
class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

/// Perfil cargado
class ProfileLoaded extends ProfileState {
  final Profile profile;

  const ProfileLoaded({required this.profile});

  @override
  List<Object?> get props => [profile];
}

/// Perfil actualizado (éxito)
class ProfileUpdated extends ProfileState {
  final Profile profile;
  final String message;

  const ProfileUpdated({
    required this.profile,
    this.message = 'Perfil actualizado correctamente',
  });

  @override
  List<Object?> get props => [profile, message];
}

/// Idioma actualizado
class LanguageUpdated extends ProfileState {
  final String message;

  const LanguageUpdated({
    this.message = 'Idioma actualizado correctamente',
  });

  @override
  List<Object?> get props => [message];
}

/// Error
class ProfileError extends ProfileState {
  final String message;

  const ProfileError({required this.message});

  @override
  List<Object?> get props => [message];
}

/// Sin perfil (usuario no autenticado)
class ProfileEmpty extends ProfileState {
  const ProfileEmpty();
}

import 'package:equatable/equatable.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

/// Cargar perfil
class LoadProfileRequested extends ProfileEvent {
  const LoadProfileRequested();
}

/// Actualizar perfil
class UpdateProfileRequested extends ProfileEvent {
  final Map<String, dynamic> fields;

  const UpdateProfileRequested({required this.fields});

  @override
  List<Object?> get props => [fields];
}

/// Actualizar idioma
class UpdateLanguageRequested extends ProfileEvent {
  final String language;

  const UpdateLanguageRequested({required this.language});

  @override
  List<Object?> get props => [language];
}

/// Limpiar perfil (al hacer logout)
class ClearProfileRequested extends ProfileEvent {
  const ClearProfileRequested();
}

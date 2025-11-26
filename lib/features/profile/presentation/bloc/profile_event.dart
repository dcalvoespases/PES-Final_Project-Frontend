import 'package:equatable/equatable.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

/// Cargar perfil desde claims del JWT
class LoadProfileFromClaimsRequested extends ProfileEvent {
  const LoadProfileFromClaimsRequested();
}

/// Revalidar perfil con backend
class RevalidateProfileRequested extends ProfileEvent {
  const RevalidateProfileRequested();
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

/// Resetear estado
class ResetProfileRequested extends ProfileEvent {
  const ResetProfileRequested();
}

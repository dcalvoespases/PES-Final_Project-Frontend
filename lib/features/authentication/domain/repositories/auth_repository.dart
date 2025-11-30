import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/user.dart';

abstract class AuthRepository {
  /// Login con email y contraseña
  Future<Either<Failure, User>> loginWithEmail({
    required String email,
    required String password,
  });

  /// Registro con email y contraseña
  Future<Either<Failure, User>> registerWithEmail({
    required String email,
    required String password,
    required String name,
    required String username,
  });

  /// Login con Google
  Future<Either<Failure, User>> loginWithGoogle();

  /// Enviar correo de recuperación de contraseña
  Future<Either<Failure, void>> sendPasswordResetEmail(String email);

  /// Cerrar sesión
  Future<Either<Failure, void>> logout();

  /// Obtener usuario actual (si existe sesión)
  Future<Either<Failure, User?>> getCurrentUser();

  /// Verificar si hay sesión activa
  Future<Either<Failure, bool>> isAuthenticated();

  /// Sincronizar con backend
  Future<Either<Failure, void>> syncWithBackend(String firebaseToken);

  // Eliminar cuenta
  Future<Either<Failure, void>> deleteAccount();
}

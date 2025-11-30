import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';
import '../datasources/backend_data_source.dart';
import '../models/auth_token_model.dart';
import '../models/user_model.dart';



class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;
  final BackendDataSource backendDataSource;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.backendDataSource,
  });

  @override
  Future<Either<Failure, User>> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      // 1. Login en Firebase
      final firebaseUser = await remoteDataSource.loginWithFirebase(
        email,
        password,
      );

      // 2. Obtener token de Firebase
      final firebaseToken = await remoteDataSource.getFirebaseIdToken();
      if (firebaseToken == null) {
        return const Left(AuthenticationFailure('No se pudo obtener token de Firebase'));
      }

      // 3. Sincronizar con backend
      final backendResponse = await backendDataSource.syncUser(firebaseToken);

      // 4. Guardar token JWT del backend
      final jwtToken = backendResponse['token'] as String;
      final tokenModel = AuthTokenModel(
        token: jwtToken,
        expiryDate: DateTime.now().add(const Duration(days: 7)),
      );
      await localDataSource.cacheToken(tokenModel);

      // 5. Crear y guardar usuario completo
      final user = UserModel.fromJson(backendResponse['user'] as Map<String, dynamic>);
      await localDataSource.cacheUser(user);

      return Right(user);
    } on AuthenticationException catch (e) {
      return Left(AuthenticationFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message ?? 'Error del servidor'));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message ?? 'Error de red'));
    } catch (e) {
      return Left(AuthenticationFailure('Error inesperado: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, User>> registerWithEmail({
    required String email,
    required String password,
    required String name,
    required String username,
  }) async {
    try {
      // 1. Registro en Firebase
      final firebaseUser = await remoteDataSource.registerWithFirebase(
        email,
        password,
        name,
      );

      // 2. Obtener token de Firebase
      final firebaseToken = await remoteDataSource.getFirebaseIdToken();
      if (firebaseToken == null) {
        return const Left(AuthenticationFailure('No se pudo obtener token de Firebase'));
      }

      // 3. Sincronizar con backend enviando datos adicionales
      final backendResponse = await backendDataSource.syncUser(
        firebaseToken,
        userData: {
          'name': name,
          'email': email,
          'username': username,
        },
      );

      // 4. Guardar token JWT del backend
      final jwtToken = backendResponse['token'] as String;
      final tokenModel = AuthTokenModel(
        token: jwtToken,
        expiryDate: DateTime.now().add(const Duration(days: 7)),
      );
      await localDataSource.cacheToken(tokenModel);

      // 5. Crear y guardar usuario completo
      final user = UserModel.fromJson(backendResponse['user'] as Map<String, dynamic>);
      await localDataSource.cacheUser(user);

      return Right(user);
    } on AuthenticationException catch (e) {
      return Left(AuthenticationFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message ?? 'Error del servidor'));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message ?? 'Error de red'));
    } catch (e) {
      return Left(AuthenticationFailure('Error inesperado: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, User>> loginWithGoogle() async {
    try {
      // 1. Login con Google en Firebase
      final firebaseUser = await remoteDataSource.loginWithGoogle();

      // 2. Obtener token de Firebase
      final firebaseToken = await remoteDataSource.getFirebaseIdToken();
      if (firebaseToken == null) {
        return const Left(AuthenticationFailure('No se pudo obtener token de Firebase'));
      }

      // 3. Sincronizar con backend
      final backendResponse = await backendDataSource.syncUser(firebaseToken);

      // 4. Guardar token JWT del backend
      final jwtToken = backendResponse['token'] as String;
      final tokenModel = AuthTokenModel(
        token: jwtToken,
        expiryDate: DateTime.now().add(const Duration(days: 7)),
      );
      await localDataSource.cacheToken(tokenModel);

      // 5. Crear y guardar usuario completo
      final user = UserModel.fromJson(backendResponse['user'] as Map<String, dynamic>);
      await localDataSource.cacheUser(user);

      return Right(user);
    } on AuthenticationException catch (e) {
      return Left(AuthenticationFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message ?? 'Error del servidor'));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message ?? 'Error de red'));
    } catch (e) {
      return Left(AuthenticationFailure('Error inesperado: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> sendPasswordResetEmail(String email) async {
    try {
      await remoteDataSource.sendPasswordResetEmail(email);
      return const Right(null);
    } on AuthenticationException catch (e) {
      return Left(AuthenticationFailure(e.message));
    } catch (e) {
      return Left(AuthenticationFailure('Error al enviar correo: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      // 1. Obtener token JWT
      final tokenModel = await localDataSource.getCachedToken();

      // 2. Logout en backend (si hay token)
      if (tokenModel != null) {
        try {
          await backendDataSource.logoutUser(tokenModel.token);
        } catch (e) {
          // Continuar aunque falle el logout en backend
        }
      }

      // 3. Logout en Firebase
      await remoteDataSource.signOut();

      // 4. Limpiar caché local
      await localDataSource.clearAllCache();

      return const Right(null);
    } catch (e) {
      return Left(AuthenticationFailure('Error al cerrar sesión: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, User?>> getCurrentUser() async {
    try {
      // Verificar si hay token válido
      final isValid = await localDataSource.isTokenValid();
      if (!isValid) {
        return const Right(null);
      }

      // Intentar obtener usuario de caché
      final cachedUser = await localDataSource.getCachedUser();
      if (cachedUser != null) {
        return Right(cachedUser);
      }

      // Si no hay caché, obtener de backend
      final tokenModel = await localDataSource.getCachedToken();
      if (tokenModel == null) {
        return const Right(null);
      }

      final user = await backendDataSource.getUserProfile(tokenModel.token);
      await localDataSource.cacheUser(user);

      return Right(user);
    } on AuthenticationException {
      // Token inválido, limpiar y devolver null
      await localDataSource.clearAllCache();
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Error al obtener usuario: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, bool>> isAuthenticated() async {
    try {
      final isValid = await localDataSource.isTokenValid();
      return Right(isValid);
    } catch (e) {
      return const Right(false);
    }
  }

  @override
  Future<Either<Failure, void>> syncWithBackend(String firebaseToken) async {
    try {
      final backendResponse = await backendDataSource.syncUser(firebaseToken);

      final jwtToken = backendResponse['token'] as String;
      final tokenModel = AuthTokenModel(
        token: jwtToken,
        expiryDate: DateTime.now().add(const Duration(days: 7)),
      );
      await localDataSource.cacheToken(tokenModel);

      final user = UserModel.fromJson(backendResponse['user'] as Map<String, dynamic>);
      await localDataSource.cacheUser(user);

      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message ?? 'Error del servidor'));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message ?? 'Error de red'));
    } catch (e) {
      return Left(ServerFailure('Error en sincronización: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteAccount() async {
    try {
      // 1. Obtener token JWT
      final tokenModel = await localDataSource.getCachedToken();

      // 2. Borrar cuenta backend (si hay token)
      if (tokenModel != null) {
        try {
          await backendDataSource.deleteUser(tokenModel.token);
        } catch (e) {
          // Continuar aunque falle el logout en backend
        }
      }

      // 3. Limpiar caché local
      await localDataSource.clearAllCache();

      return const Right(null);
    } catch (e) {
      return Left(AuthenticationFailure('Error al borrar cuenta: ${e.toString()}'));
    }
  }
}
      
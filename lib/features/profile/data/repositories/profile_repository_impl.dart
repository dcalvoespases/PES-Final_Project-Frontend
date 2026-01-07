import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_local_data_source.dart';
import '../datasources/profile_remote_data_source.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource remoteDataSource;
  final ProfileLocalDataSource localDataSource;

  ProfileRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, Profile>> getProfile() async {
    try {
      final profile = await remoteDataSource.getProfile();
      await localDataSource.cacheProfile(profile);
      return Right(profile);
    } on AuthenticationException {
      return const Left(AuthenticationFailure('Sesión no autenticada'));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message ?? 'Error del servidor'));
    } catch (e) {
      // Si falla, intentar caché
      try {
        final cachedProfile = await localDataSource.getCachedProfile();
        if (cachedProfile != null) {
          return Right(cachedProfile);
        } else {
          return const Left(ServerFailure('Error al obtener perfil'));
        }
      } on CacheException {
        return const Left(CacheFailure('Datos en caché no disponibles'));
      }
    }
  }

  @override
  Future<Either<Failure, Profile>> updateProfile(
    Map<String, dynamic> fields,
  ) async {
    try {
      final profile = await remoteDataSource.updateProfile(fields);
      await localDataSource.cacheProfile(profile);
      return Right(profile);
    } on AuthenticationException {
      return const Left(AuthenticationFailure('Sesión no autenticada'));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message ?? 'Error del servidor'));
    } catch (e) {
      return const Left(ServerFailure('Error al actualizar perfil'));
    }
  }

  @override
  Future<Either<Failure, void>> updateLanguage(String language) async {
    try {
      await remoteDataSource.updateLanguage(language);
      return const Right(null);
    } on AuthenticationException {
      return const Left(AuthenticationFailure('Sesión no autenticada'));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message ?? 'Error del servidor'));
    } catch (e) {
      return const Left(ServerFailure('Error al actualizar idioma'));
    }
  }
}

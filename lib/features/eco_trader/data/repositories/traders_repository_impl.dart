/// =============================================================================
/// DATA LAYER: Repository Implementation
/// =============================================================================
/// Implementa el contrato TradersRepository
/// =============================================================================
library;

import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/trader_user.dart';
import '../../domain/repositories/traders_repository.dart';
import '../datasources/traders_local_data_source.dart';

class TradersRepositoryImpl implements TradersRepository {
  final TradersLocalDataSource localDataSource;

  TradersRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, List<TraderUser>>> getTraders() async {
    try {
      final traderModels = await localDataSource.getLocalTraders();
      return Right(traderModels);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message ?? 'Error al cargar usuarios'));
    } catch (e) {
      return Left(CacheFailure('Error inesperado: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<TraderUser>>> searchTraders(String query) async {
    try {
      final allTraders = await localDataSource.getLocalTraders();
      
      final filtered = allTraders
          .where((t) => 
              t.name.toLowerCase().contains(query.toLowerCase()) ||
              t.town.toLowerCase().contains(query.toLowerCase())
          )
          .toList();
      
      return Right(filtered);
    } catch (e) {
      return Left(CacheFailure('Error en búsqueda: ${e.toString()}'));
    }
  }
}

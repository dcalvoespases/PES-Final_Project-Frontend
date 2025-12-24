import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/ecopoint_transaction.dart';
import '../../domain/entities/ecopoint_action.dart';
import '../../domain/repositories/ecopoints_repository.dart';
import '../datasources/ecopoints_remote_data_source.dart';
import '../models/ecopoint_action_model.dart';

class EcoPointsRepositoryImpl implements EcoPointsRepository {
  final EcoPointsRemoteDataSource remoteDataSource;

  EcoPointsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<EcoPointTransaction>>> getTransactionHistory() async {
    try {
      final transactions = await remoteDataSource.getTransactionHistory();
      return Right(transactions);
    } on ServerException {
      return const Left(ServerFailure('Error al obtener historial de transacciones'));
    } catch (e) {
      return const Left(ServerFailure('Error desconocido'));
    }
  }

  @override
  Future<Either<Failure, int>> getCurrentPoints() async {
    try {
      final points = await remoteDataSource.getCurrentPoints();
      return Right(points);
    } on ServerException {
      return const Left(ServerFailure('Error al obtener puntos actuales'));
    } catch (e) {
      return const Left(ServerFailure('Error desconocido'));
    }
  }

  @override
  Future<Either<Failure, void>> submitAction(EcoPointAction action) async {
    try {
      final actionModel = EcoPointActionModel.fromEntity(action);
      await remoteDataSource.submitAction(actionModel);
      return const Right(null);
    } on ServerException {
      return const Left(ServerFailure('Error al enviar la acción'));
    } catch (e) {
      return const Left(ServerFailure('Error desconocido'));
    }
  }
}

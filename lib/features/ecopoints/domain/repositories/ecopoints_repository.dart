import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/ecopoint_transaction.dart';
import '../entities/ecopoint_action.dart';

abstract class EcoPointsRepository {
  Future<Either<Failure, List<EcoPointTransaction>>> getTransactionHistory();
  Future<Either<Failure, int>> getCurrentPoints();
  Future<Either<Failure, void>> submitAction(EcoPointAction action);
}

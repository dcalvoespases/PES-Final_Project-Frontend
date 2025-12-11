import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/ecopoint_transaction.dart';

abstract class EcoPointsRepository {
  Future<Either<Failure, List<EcoPointTransaction>>> getTransactionHistory();
  Future<Either<Failure, int>> getCurrentPoints();
}

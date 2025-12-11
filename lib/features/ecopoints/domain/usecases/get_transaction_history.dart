import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/ecopoint_transaction.dart';
import '../repositories/ecopoints_repository.dart';

class GetTransactionHistory implements UseCase<List<EcoPointTransaction>, NoParams> {
  final EcoPointsRepository repository;

  GetTransactionHistory(this.repository);

  @override
  Future<Either<Failure, List<EcoPointTransaction>>> call(NoParams params) async {
    return await repository.getTransactionHistory();
  }
}

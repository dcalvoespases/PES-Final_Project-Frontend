import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/ecopoints_repository.dart';

class GetCurrentPoints implements UseCase<int, NoParams> {
  final EcoPointsRepository repository;

  GetCurrentPoints(this.repository);

  @override
  Future<Either<Failure, int>> call(NoParams params) async {
    return await repository.getCurrentPoints();
  }
}

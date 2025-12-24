import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/ecopoint_action.dart';
import '../repositories/ecopoints_repository.dart';

class SubmitActionParams {
  final EcoPointAction action;

  SubmitActionParams(this.action);
}

class SubmitActionUseCase implements UseCase<void, SubmitActionParams> {
  final EcoPointsRepository repository;

  SubmitActionUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(SubmitActionParams params) async {
    return await repository.submitAction(params.action);
  }
}

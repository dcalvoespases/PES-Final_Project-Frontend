import '../repositories/valoration_repository.dart';

class CreateValoration {
  final ValorationRepository repository;
  CreateValoration(this.repository);

  Future call(String reservationId, double score, String comment, String backendJwt) async {
    return await repository.create(reservationId, score, comment, backendJwt);
  }
}

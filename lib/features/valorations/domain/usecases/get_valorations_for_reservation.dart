import '../repositories/valoration_repository.dart';

class GetValorationsForReservation {
  final ValorationRepository repository;
  GetValorationsForReservation(this.repository);

  Future call(String reservationId) async {
    return await repository.getByReservation(reservationId);
  }
}

import '../entities/valoration.dart';

abstract class ValorationRepository {
  Future<List<Valoration>> getByReservation(String reservationId);

  Future<Valoration> create(String reservationId, double score, String comment, String backendJwt);

  Future<List<Valoration>> getReceived(String userId);

  Future<double> getScore(String userId);
}

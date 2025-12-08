import '../../domain/entities/valoration.dart';
import '../../domain/repositories/valoration_repository.dart';
import '../models/valoration_model.dart';
import '../datasources/valoration_remote_data_source.dart';

class ValorationRepositoryImpl implements ValorationRepository {
  final ValorationRemoteDataSource remoteDataSource;

  ValorationRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<Valoration>> getByReservation(String reservationId) async {
    final list = await remoteDataSource.getByReservation(reservationId);
    return list;
  }

  @override
  Future<Valoration> create(String reservationId, double score, String comment, String backendJwt) async {
    final model = await remoteDataSource.create(reservationId, score, comment, backendJwt);
    return model;
  }

  @override
  Future<List<Valoration>> getReceived(String userId) async {
    final list = await remoteDataSource.getReceived(userId);
    return list;
  }

  @override
  Future<double> getScore(String userId) async {
    return await remoteDataSource.getScore(userId);
  }
}

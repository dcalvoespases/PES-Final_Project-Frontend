import '../../../../core/error/exceptions.dart';
import '../../../authentication/data/datasources/auth_local_data_source.dart';
import '../models/ecopoint_transaction_model.dart';

abstract class EcoPointsRemoteDataSource {
  Future<List<EcoPointTransactionModel>> getTransactionHistory();
  Future<int> getCurrentPoints();
}

class EcoPointsRemoteDataSourceImpl implements EcoPointsRemoteDataSource {
  final AuthLocalDataSource authLocalDataSource;

  EcoPointsRemoteDataSourceImpl({required this.authLocalDataSource});

  @override
  Future<List<EcoPointTransactionModel>> getTransactionHistory() async {
    try {
      // TODO: Replace with actual API call
      // final response = await client.get(Uri.parse('$baseUrl/ecopoints/transactions'));
      
      // Simulated data for now
      await Future.delayed(const Duration(milliseconds: 500));
      
      return [
        EcoPointTransactionModel(
          id: '1',
          points: 50,
          type: 'earn',
          description: 'Reciclaje de plástico',
          date: DateTime.now().subtract(const Duration(days: 1)),
        ),
        EcoPointTransactionModel(
          id: '2',
          points: 30,
          type: 'earn',
          description: 'Reciclaje de vidrio',
          date: DateTime.now().subtract(const Duration(days: 3)),
        ),
        EcoPointTransactionModel(
          id: '3',
          points: -20,
          type: 'spend',
          description: 'Canje por descuento',
          date: DateTime.now().subtract(const Duration(days: 5)),
        ),
        EcoPointTransactionModel(
          id: '4',
          points: 100,
          type: 'earn',
          description: 'Reciclaje de papel',
          date: DateTime.now().subtract(const Duration(days: 7)),
        ),
      ];
    } catch (e) {
      throw ServerException();
    }
  }

  @override
  Future<int> getCurrentPoints() async {
    try {
      final claims = await authLocalDataSource.getBackendTokenClaims();
      if (claims == null) {
        throw AuthenticationException('No se pudieron decodificar las claims del token');
      }

      final points = claims['points'];
      if (points == null) {
        return 0;
      }

      return points is int ? points : int.tryParse(points.toString()) ?? 0;
    } catch (e) {
      throw ServerException();
    }
  }
}

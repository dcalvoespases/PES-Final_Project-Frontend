import '../../../../core/error/exceptions.dart';
import '../models/ecopoint_transaction_model.dart';
import '../models/ecopoint_action_model.dart';

abstract class EcoPointsRemoteDataSource {
  Future<List<EcoPointTransactionModel>> getTransactionHistory();
  Future<int> getCurrentPoints();
  Future<void> submitAction(EcoPointActionModel action);
}

class EcoPointsRemoteDataSourceImpl implements EcoPointsRemoteDataSource {
  // TODO: Inject HTTP client when backend is ready
  // final http.Client client;
  
  EcoPointsRemoteDataSourceImpl();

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
      // TODO: Replace with actual API call
      // final response = await client.get(Uri.parse('$baseUrl/ecopoints/current'));
      
      // Simulated data for now
      await Future.delayed(const Duration(milliseconds: 300));
      return 160; // Sum of example transactions: 50 + 30 - 20 + 100
    } catch (e) {
      throw ServerException();
    }
  }

  @override
  Future<void> submitAction(EcoPointActionModel action) async {
    try {
      // TODO: Replace with actual API call
      // final response = await client.post(
      //   Uri.parse('$baseUrl/ecopoints/actions'),
      //   body: json.encode(action.toJson()),
      //   headers: {'Content-Type': 'application/json'},
      // );
      
      // Simulated delay for now
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Simulate successful submission
      print('Action submitted: ${action.toJson()}');
    } catch (e) {
      throw ServerException();
    }
  }
}

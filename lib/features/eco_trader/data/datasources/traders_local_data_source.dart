/// =============================================================================
/// DATA LAYER: Local Data Source
/// =============================================================================
/// Obtiene usuarios traders de fuente local (hardcoded por ahora)
/// =============================================================================
library;

import '../models/trader_user_model.dart';

abstract class TradersLocalDataSource {
  Future<List<TraderUserModel>> getLocalTraders();
}

class TradersLocalDataSourceImpl implements TradersLocalDataSource {
  @override
  Future<List<TraderUserModel>> getLocalTraders() async {
    // Simulamos delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Lista de usuarios traders
    final localData = [
      {
        'name': 'María García',
        'town': 'Girona',
        'avatar': 'https://i.pravatar.cc/150?img=1',
        'ecoPoints': 450,
        'productsCount': 8,
      },
      {
        'name': 'Juan López',
        'town': 'Lleida',
        'avatar': 'https://i.pravatar.cc/150?img=2',
        'ecoPoints': 320,
        'productsCount': 5,
      },
      {
        'name': 'Ana Martínez',
        'town': 'Barcelona',
        'avatar': 'https://i.pravatar.cc/150?img=3',
        'ecoPoints': 780,
        'productsCount': 12,
      },
      {
        'name': 'Carlos Ruiz',
        'town': 'Tarragona',
        'avatar': 'https://i.pravatar.cc/150?img=4',
        'ecoPoints': 210,
        'productsCount': 3,
      },
      {
        'name': 'Laura Sánchez',
        'town': 'Girona',
        'avatar': 'https://i.pravatar.cc/150?img=5',
        'ecoPoints': 590,
        'productsCount': 9,
      },
      {
        'name': 'Pedro Fernández',
        'town': 'Lleida',
        'avatar': 'https://i.pravatar.cc/150?img=6',
        'ecoPoints': 410,
        'productsCount': 6,
      },
      {
        'name': 'Isabel Torres',
        'town': 'Barcelona',
        'avatar': 'https://i.pravatar.cc/150?img=7',
        'ecoPoints': 880,
        'productsCount': 15,
      },
      {
        'name': 'Miguel Ramírez',
        'town': 'Tarragona',
        'avatar': 'https://i.pravatar.cc/150?img=8',
        'ecoPoints': 340,
        'productsCount': 4,
      },
    ];

    return localData
        .asMap()
        .entries
        .map((entry) => TraderUserModel.fromLocal(entry.value, entry.key))
        .toList();
  }
}

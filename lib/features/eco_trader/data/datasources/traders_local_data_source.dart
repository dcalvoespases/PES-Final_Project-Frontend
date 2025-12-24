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
        'username': 'mgarcia',
        'town': 'Girona',
        'avatar': 'https://i.pravatar.cc/150?img=1',
        'ecoPoints': 450,
        'productsCount': 8,
      },
      {
        'name': 'Juan López',
        'username': 'jlopez',
        'town': 'Lleida',
        'avatar': 'https://i.pravatar.cc/150?img=2',
        'ecoPoints': 320,
        'productsCount': 5,
      },
      {
        'name': 'Ana Martínez',
        'username': 'amartinez',
        'town': 'Barcelona',
        'avatar': 'https://i.pravatar.cc/150?img=3',
        'ecoPoints': 780,
        'productsCount': 12,
      },
      {
        'name': 'Carlos Ruiz',
        'username': 'cruiz',
        'town': 'Tarragona',
        'avatar': 'https://i.pravatar.cc/150?img=4',
        'ecoPoints': 210,
        'productsCount': 3,
      },
      {
        'name': 'Laura Sánchez',
        'username': 'lsanchez',
        'town': 'Girona',
        'avatar': 'https://i.pravatar.cc/150?img=5',
        'ecoPoints': 590,
        'productsCount': 9,
      },
      {
        'name': 'Pedro Fernández',
        'username': 'pfernandez',
        'town': 'Lleida',
        'avatar': 'https://i.pravatar.cc/150?img=6',
        'ecoPoints': 410,
        'productsCount': 6,
      },
      {
        'name': 'Isabel Torres',
        'username': 'itorres',
        'town': 'Barcelona',
        'avatar': 'https://i.pravatar.cc/150?img=7',
        'ecoPoints': 880,
        'productsCount': 15,
      },
      {
        'name': 'Miguel Ramírez',
        'username': 'mramirez',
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

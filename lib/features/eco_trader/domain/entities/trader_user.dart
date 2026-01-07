/// =============================================================================
/// DOMAIN LAYER: Entity
/// =============================================================================
/// Entidad "TraderUser" del dominio.
/// Representa un usuario en el marketplace de EcoTrader.
/// =============================================================================
library;

import 'package:equatable/equatable.dart';

class TraderUser extends Equatable {
  final String id;
  final String name;
  final String username;
  final String town;
  final String? avatarUrl;
  final String? description;
  final int? ecoPoints;
  final int? productsCount; // Cantidad de productos que ofrece

  const TraderUser({
    required this.id,
    required this.name,
    required this.username,
    required this.town,
    this.avatarUrl,
    this.description,
    this.ecoPoints,
    this.productsCount,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    username,
    town,
    avatarUrl,
    description,
    ecoPoints,
    productsCount,
  ];
}

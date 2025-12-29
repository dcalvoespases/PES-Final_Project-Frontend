/// =============================================================================
/// DOMAIN LAYER: Entity
/// =============================================================================
/// Entidad "Product" para representar un producto en EcoTrader.
/// =============================================================================
library;

import 'package:equatable/equatable.dart';

class Product extends Equatable {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final int? ecoPoints; // coste en ecopoints o precio
  final String traderId;
  final String? tradeId; // id del trade si viene separado del publication id

  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.traderId, this.ecoPoints,
    this.tradeId,
  });

  @override
  List<Object?> get props => [id, title, description, imageUrl, ecoPoints, traderId, tradeId];
}

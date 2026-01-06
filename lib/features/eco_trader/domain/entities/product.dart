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
  final String? imageUrl; // Nullable para soportar eliminación de imagen
  final int? price; // coste en ecopoints o precio
  final String traderId;
  final String? tradeId; // id del trade si viene separado del publication id
  final String status; // pending | completed | cancelled
  final String itemState; // new | little_used | widely_used | bad_condition

  const Product({
    required this.id,
    required this.title,
    required this.description,
    this.imageUrl, // Ahora es opcional
    required this.traderId, 
    this.price,
    this.tradeId,
    this.status = 'pending',
    this.itemState = 'new',
  });

  @override
  List<Object?> get props => [id, title, description, imageUrl, price, traderId, tradeId, status, itemState];
}

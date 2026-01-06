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
  final int? price;
  final String traderId;
  final String? tradeId;
  final String status;
  final String itemState;
  final bool isReserved;

  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.traderId,
    this.price,
    this.tradeId,
    this.status = 'pending',
    this.itemState = 'new',
    this.isReserved = false,
  });

  Product copyWith({bool? isReserved}) {
    return Product(
      id: id,
      title: title,
      description: description,
      imageUrl: imageUrl,
      price: price,
      traderId: traderId,
      tradeId: tradeId,
      status: status,
      itemState: itemState,
      isReserved: isReserved ?? this.isReserved,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        imageUrl,
        price,
        traderId,
        tradeId,
        status,
        itemState,
        isReserved,
      ];
}

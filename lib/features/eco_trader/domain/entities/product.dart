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
  final String? tradeId;
  final String status;
  final String itemState;
  final bool isReserved;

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
    this.isReserved = false,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['product_id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      imageUrl: json['image_url']?.toString() ?? '',
      price: json['points_price'] is int
          ? json['points_price']
          : int.tryParse(json['points_price']?.toString() ?? ''),
      traderId: json['trader_id']?.toString() ?? '',
      tradeId: json['trade_id']?.toString(),
      status: json['status']?.toString() ?? 'pending',
      itemState: json['item_state']?.toString() ?? 'new',
      isReserved: json['is_reserved'] == true,
    );
  }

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

  /// Serializa el producto a JSON para uso en requests o persistencia
  Map<String, dynamic> toJson() {
    return {
      'product_id': id,
      'title': title,
      'description': description,
      'image_url': imageUrl,
      'points_price': price,
      'trader_id': traderId,
      'trade_id': tradeId,
      'status': status,
      'item_state': itemState,
      'is_reserved': isReserved,
    };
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

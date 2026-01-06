import 'package:peskaos_front/features/eco_trader/domain/entities/product.dart';

class Trade {
  final String tradeId;
  final Product? product;
  final int pointsPrice;
  final String itemState;
  final DateTime createdAt;

  Trade({
    required this.tradeId,
    required this.product,
    required this.pointsPrice,
    required this.itemState,
    required this.createdAt,
  });

  factory Trade.fromJson(Map<String, dynamic> json) {
    return Trade(
      tradeId: json['trade_id']?.toString() ?? '',
      product: json['publication'] != null
          ? Product.fromJson(json['publication'] as Map<String, dynamic>)
          : null,
      pointsPrice: json['points_price'] is int
          ? json['points_price']
          : int.tryParse(json['points_price']?.toString() ?? '') ?? 0,
      itemState: json['item_state']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'trade_id': tradeId,
      'publication': product?.toJson(),
      'points_price': pointsPrice,
      'item_state': itemState,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

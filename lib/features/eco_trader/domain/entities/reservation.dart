import 'package:peskaos_front/features/eco_trader/domain/entities/trade.dart';
import 'package:peskaos_front/features/eco_trader/domain/entities/trader_user.dart';

class Reservation {
  final String reservationId;
  final Trade? trade;
  final TraderUser? traderUser;
  final String status;
  final DateTime createdAt;

  const Reservation({
    required this.reservationId,
    required this.trade,
    required this.traderUser,
    required this.status,
    required this.createdAt,
  });

  factory Reservation.fromJson(Map<String, dynamic> json) {
    return Reservation(
      reservationId: json['reservation_id']?.toString() ?? '',
      trade: json['trade'] != null
          ? Trade.fromJson(json['trade'] as Map<String, dynamic>)
          : null,
      traderUser: json['client'] != null
          ? TraderUser(
              id: json['client']['uid']?.toString() ?? '',
              name: json['client']['name']?.toString() ?? '',
              username: json['client']['username']?.toString() ?? '',
              town: json['client']['address']?.toString() ?? '',
              avatarUrl: json['client']['profile_picture']?.toString(),
              description: json['client']['description']?.toString(),
              ecoPoints: json['client']['points'] is int
                  ? json['client']['points']
                  : int.tryParse(json['client']['points']?.toString() ?? ''),
              productsCount: null,
            )
          : null,
      status: json['confirmed'] == true ? 'confirmed' : 'pending',
      createdAt: DateTime.tryParse(
            json['reservation_date']?.toString() ?? '',
          ) ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'reservation_id': reservationId,
      'trade': trade?.toJson(),
      'client': traderUser != null
          ? {
              'uid': traderUser!.id,
              'name': traderUser!.name,
              'username': traderUser!.username,
              'address': traderUser!.town,
              'profile_picture': traderUser!.avatarUrl,
              'description': traderUser!.description,
              'points': traderUser!.ecoPoints,
            }
          : null,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

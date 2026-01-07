import 'package:equatable/equatable.dart';
import 'package:peskaos_front/features/eco_trader/domain/entities/trade.dart';

class Reservation extends Equatable {
  final String reservationId;
  final String tradeId;
  final String clientId;
  final DateTime reservationDate;
  final bool confirmed;
  final Trade? trade;

  const Reservation({
    required this.reservationId,
    required this.tradeId,
    required this.clientId,
    required this.reservationDate,
    required this.confirmed,
    this.trade,
  });

  factory Reservation.fromJson(Map<String, dynamic> json) {
    return Reservation(
      reservationId: json['reservation_id']?.toString() ?? '',
      tradeId: json['trade_id']?.toString() ?? '',
      clientId: json['client_id']?.toString() ?? '',
      reservationDate: json['reservation_date'] != null
          ? DateTime.parse(json['reservation_date'].toString())
          : DateTime.now(),
      confirmed: json['confirmed'] == true,
      trade: json['trade'] != null ? Trade.fromJson(json['trade']) : null,
    );
  }

  @override
  List<Object?> get props => [
        reservationId,
        tradeId,
        clientId,
        reservationDate,
        confirmed,
        trade,
      ];
}

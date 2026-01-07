import 'package:equatable/equatable.dart';

class Trade extends Equatable {
  final String tradeId;
  final String publicationId;
  final String itemState;
  final int pointsPrice;
  final DateTime createdAt;
  final Publication? publication;

  const Trade({
    required this.tradeId,
    required this.publicationId,
    required this.itemState,
    required this.pointsPrice,
    required this.createdAt,
    this.publication,
  });

  factory Trade.fromJson(Map<String, dynamic> json) {
    return Trade(
      tradeId: json['trade_id']?.toString() ?? '',
      publicationId: json['publication_id']?.toString() ?? '',
      itemState: json['item_state']?.toString() ?? '',
      pointsPrice: json['points_price'] is int
          ? json['points_price']
          : int.tryParse(json['points_price']?.toString() ?? '') ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'].toString())
          : DateTime.now(),
      publication: json['publication'] != null
          ? Publication.fromJson(json['publication'])
          : null,
    );
  }

  @override
  List<Object?> get props => [
    tradeId,
    publicationId,
    itemState,
    pointsPrice,
    createdAt,
    publication,
  ];
}

class Publication extends Equatable {
  final String publicationId;
  final String title;
  final String description;
  final DateTime date;
  final String publicationState;
  final String clientId;
  final String? institutionId;

  const Publication({
    required this.publicationId,
    required this.title,
    required this.description,
    required this.date,
    required this.publicationState,
    required this.clientId,
    this.institutionId,
  });

  factory Publication.fromJson(Map<String, dynamic> json) {
    return Publication(
      publicationId: json['publication_id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      date: json['date'] != null
          ? DateTime.parse(json['date'].toString())
          : DateTime.now(),
      publicationState: json['publication_state']?.toString() ?? '',
      clientId: json['client_id']?.toString() ?? '',
      institutionId: json['institution_id']?.toString(),
    );
  }

  @override
  List<Object?> get props => [
    publicationId,
    title,
    description,
    date,
    publicationState,
    clientId,
    institutionId,
  ];
}

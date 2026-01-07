import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:peskaos_front/features/eco_trader/domain/entities/trade.dart';

class TraderUser {
  final String uid;
  final String username;
  final String name;
  final String? email;
  final String? profilePicture;
  final int? points;

  TraderUser({
    required this.uid,
    required this.username,
    required this.name,
    this.email,
    this.profilePicture,
    this.points,
  });

  factory TraderUser.fromJson(Map<String, dynamic> json) {
    return TraderUser(
      uid: json['uid'] ?? json['user_id'] ?? json['id'] ?? '',
      username: json['username'] ?? 'Unknown',
      name: json['name'] ?? 'Unknown',
      email: json['email'],
      profilePicture: json['profile_picture'],
      points: json['points'],
    );
  }
}

class Reservation {
  final String reservationId;
  final String? tradeId;
  final String? publicationId;
  final String? status; // Pending, Completed, Cancelled
  final DateTime? createdAt;

  // Datos del producto
  final String? publicationTitle;
  final int? ecoPoints;

  // Solicitante (datos anidados del usuario)
  final String? clientId;
  final String? clientUsername;
  final String? clientName;
  final String? clientEmail;
  final String? clientProfilePicture;
  final int? clientPoints;

  Reservation({
    required this.reservationId,
    this.tradeId,
    this.publicationId,
    this.status,
    this.createdAt,
    this.publicationTitle,
    this.ecoPoints,
    this.clientId,
    this.clientUsername,
    this.clientName,
    this.clientEmail,
    this.clientProfilePicture,
    this.clientPoints,
  });

  factory Reservation.fromJson(Map<String, dynamic> json) {
    try {
      debugPrint('');
      debugPrint('🔄 Parseando Reservation.fromJson()');
      
      // Extrae reservation_id
      final reservationId = (json['reservation_id'] ?? json['id'] ?? '').toString();
      debugPrint('   📋 reservation_id: $reservationId');

      // ✅ IMPORTANTE: Parsear estructura anidada "solicitante"
      Map<String, dynamic> solicitante = {};
      if (json['solicitante'] is Map<String, dynamic>) {
        solicitante = json['solicitante'] as Map<String, dynamic>;
        debugPrint('   ✅ solicitante anidado encontrado');
      }

      // Extrae datos del cliente desde "solicitante" o nivel raíz
      final clientId = (solicitante['uid'] ?? json['client_id'] ?? json['uid'] ?? '').toString();
      final clientUsername = (solicitante['username'] ?? json['client_username'] ?? json['username'] ?? '').toString();
      final clientName = (solicitante['name'] ?? json['client_name'] ?? json['name'] ?? '').toString();
      final clientEmail = (solicitante['email'] ?? json['client_email'] ?? json['email'] ?? '').toString();
      final clientProfilePicture = (solicitante['profile_picture'] ?? json['client_profile_picture'] ?? json['profile_picture']).toString();
      final clientPoints = _parseToInt(solicitante['points'] ?? json['client_points'] ?? json['points']);

      debugPrint('   👤 Cliente: $clientUsername');
      debugPrint('   ✉️ Email: $clientEmail');
      debugPrint('   ⭐ Puntos: $clientPoints');

      // Extrae otros campos
      final tradeId = (json['trade_id'] ?? '').toString();
      final publicationId = (json['publication_id'] ?? '').toString();
      final status = (json['status'] ?? 'Pending').toString();
      final publicationTitle = (json['publication_title'] ?? json['title'] ?? '').toString();
      final ecoPoints = _parseToInt(json['eco_points'] ?? json['ecoPoints'] ?? json['points']);

      debugPrint('   📦 Publicación: $publicationTitle');
      debugPrint('   🌿 EcoPoints: $ecoPoints');

      DateTime? createdAt;
      if (json['created_at'] != null) {
        try {
          createdAt = DateTime.parse(json['created_at'].toString());
          debugPrint('   📅 Fecha: $createdAt');
        } catch (e) {
          debugPrint('   ⚠️ No se pudo parsear fecha: ${json['created_at']}');
        }
      }

      debugPrint('   ✅ Reserva parseada correctamente');
      debugPrint('');

      return Reservation(
        reservationId: reservationId,
        tradeId: tradeId.isEmpty ? null : tradeId,
        publicationId: publicationId.isEmpty ? null : publicationId,
        status: status,
        createdAt: createdAt,
        publicationTitle: publicationTitle.isEmpty ? null : publicationTitle,
        ecoPoints: ecoPoints,
        clientId: clientId.isEmpty ? null : clientId,
        clientUsername: clientUsername.isEmpty ? null : clientUsername,
        clientName: clientName.isEmpty ? null : clientName,
        clientEmail: clientEmail.isEmpty ? null : clientEmail,
        clientProfilePicture: clientProfilePicture.isEmpty || clientProfilePicture == 'null' ? null : clientProfilePicture,
        clientPoints: clientPoints,
      );
    } catch (e, st) {
      debugPrint('❌ Error parseando Reservation: $e');
      debugPrint('   StackTrace: $st');
      debugPrint('   JSON: $json');
      debugPrint('');
      rethrow;
    }
  }

  /// Helper para convertir valores a int de forma segura
  static int? _parseToInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  Map<String, dynamic> toJson() => {
    'reservation_id': reservationId,
    'trade_id': tradeId,
    'publication_id': publicationId,
    'status': status,
    'client_id': clientId,
    'client_username': clientUsername,
    'client_name': clientName,
    'client_email': clientEmail,
    'client_profile_picture': clientProfilePicture,
    'client_points': clientPoints,
    'publication_title': publicationTitle,
    'eco_points': ecoPoints,
    'created_at': createdAt?.toIso8601String(),
  };

  @override
  String toString() {
    return 'Reservation('
        'id: $reservationId, '
        'cliente: $clientUsername, '
        'publicación: $publicationTitle, '
        'ecoPoints: $ecoPoints, '
        'puntos cliente: $clientPoints'
        ')';
  }
}

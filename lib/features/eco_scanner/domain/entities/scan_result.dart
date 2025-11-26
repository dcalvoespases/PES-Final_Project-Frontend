import 'package:equatable/equatable.dart';

/// Entidad que representa el resultado de un escaneo
class ScanResult extends Equatable {
  final String barcode;
  final String format; // EAN-13, QR, etc.
  final DateTime scannedAt;
  final String? productId; // ID si se encontró el producto

  const ScanResult({
    required this.barcode,
    required this.format,
    required this.scannedAt,
    this.productId,
  });

  @override
  List<Object?> get props => [barcode, format, scannedAt, productId];
}

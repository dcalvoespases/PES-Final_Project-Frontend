import '../../domain/entities/scan_result.dart';

/// Modelo de datos para ScanResult
class ScanResultModel extends ScanResult {
  const ScanResultModel({
    required super.barcode,
    required super.format,
    required super.scannedAt,
    super.productId,
  });

  /// Crear desde JSON (para caché local)
  factory ScanResultModel.fromJson(Map<String, dynamic> json) {
    return ScanResultModel(
      barcode: json['barcode'] as String,
      format: json['format'] as String,
      scannedAt: DateTime.parse(json['scannedAt'] as String),
      productId: json['productId'] as String?,
    );
  }

  /// Convertir a JSON (para caché local)
  Map<String, dynamic> toJson() {
    return {
      'barcode': barcode,
      'format': format,
      'scannedAt': scannedAt.toIso8601String(),
      'productId': productId,
    };
  }

  /// Crear desde entidad
  factory ScanResultModel.fromEntity(ScanResult entity) {
    return ScanResultModel(
      barcode: entity.barcode,
      format: entity.format,
      scannedAt: entity.scannedAt,
      productId: entity.productId,
    );
  }
}

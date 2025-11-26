import 'package:equatable/equatable.dart';

/// Entidad que representa información de un producto escaneado
class ProductInfo extends Equatable {
  final String id;
  final String name;
  final String? brand;
  final String? category;
  final String? imageUrl;
  final String? description;
  final String containerType; // Tipo de contenedor (amarillo, azul, verde, etc.)
  final RecyclingInfo? recyclingInfo;
  final bool isRecyclable;
  final int? ecoPoints; // Puntos que gana al reciclar

  const ProductInfo({
    required this.id,
    required this.name,
    this.brand,
    this.category,
    this.imageUrl,
    this.description,
    required this.containerType,
    this.recyclingInfo,
    required this.isRecyclable,
    this.ecoPoints,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        brand,
        category,
        imageUrl,
        description,
        containerType,
        recyclingInfo,
        isRecyclable,
        ecoPoints,
      ];
}

/// Información específica de reciclaje
class RecyclingInfo extends Equatable {
  final String material; // Plástico, Vidrio, Metal, Papel, Orgánico, etc.
  final List<String>? instructions; // Instrucciones de reciclaje (opcional)
  final String? additionalInfo; // Información adicional (opcional)

  const RecyclingInfo({
    required this.material,
    this.instructions,
    this.additionalInfo,
  });

  @override
  List<Object?> get props => [material, instructions, additionalInfo];
}

/// Enum para tipos de contenedores (para validación en la UI)
enum ContainerType {
  amarillo('amarillo', 'Envases', '🟡'),
  azul('azul', 'Papel y Cartón', '🔵'),
  verde('verde', 'Vidrio', '🟢'),
  marron('marrón', 'Orgánico', '🟤'),
  gris('gris', 'Resto', '⚫'),
  naranja('naranja', 'Aceite', '🟠'),
  rojo('rojo', 'Peligroso', '🔴');

  final String value;
  final String displayName;
  final String emoji;

  const ContainerType(this.value, this.displayName, this.emoji);

  static ContainerType? fromString(String value) {
    try {
      return ContainerType.values.firstWhere(
        (type) => type.value.toLowerCase() == value.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }
}

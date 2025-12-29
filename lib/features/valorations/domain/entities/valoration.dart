class Valoration {
  final String id;
  final double score;
  final String comment;
  final String reservationId;
  final String valorationOwner;
  final String valorationTarget;
  final DateTime? createdAt;

  Valoration({
    required this.id,
    required this.score,
    required this.comment,
    required this.reservationId,
    required this.valorationOwner,
    required this.valorationTarget,
    this.createdAt,
  });
}

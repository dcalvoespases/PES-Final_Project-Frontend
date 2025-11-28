import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/waste_detection_response.dart';
import '../repositories/detect_repository.dart';

class DetectWaste {
  final DetectRepository repository;

  DetectWaste(this.repository);

  Future<Either<Failure, WasteDetectionResponse>> call(Uint8List imageBytes) async {
    return await repository.detectWaste(imageBytes);
  }
}

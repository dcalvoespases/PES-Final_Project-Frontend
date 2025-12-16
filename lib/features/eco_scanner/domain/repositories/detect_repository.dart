import 'dart:typed_data';

import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/waste_detection_response.dart';

abstract class DetectRepository {
  Future<Either<Failure, WasteDetectionResponse>> detectWaste(Uint8List imageBytes);
}

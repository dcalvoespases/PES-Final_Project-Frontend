import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/waste_detection_response.dart';
import 'dart:typed_data';

abstract class DetectRepository {
  Future<Either<Failure, WasteDetectionResponse>> detectWaste(Uint8List imageBytes);
}

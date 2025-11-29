import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/error/failures.dart';
import '../../data/datasources/detect_remote_data_source.dart';
import '../../domain/entities/waste_detection_response.dart';
import '../../domain/repositories/detect_repository.dart';
import 'dart:typed_data';

class DetectRepositoryImpl implements DetectRepository {
  final DetectRemoteDataSource remoteDataSource;

  DetectRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, WasteDetectionResponse>> detectWaste(Uint8List imageBytes) async {
    try {
      final result = await remoteDataSource.detect(imageBytes);
      return Right(result);
    } catch (e, st) {
      // Normalize message: remove 'Exception:' prefixes and wrapper text
      String raw = e.toString();
      String msg = raw.replaceAll('Exception: ', '').trim();
      // If message contains common auth keywords, map to AuthenticationFailure
      final lower = msg.toLowerCase();
      if (lower.contains('token') || lower.contains('unauthor') || lower.contains('api key') || lower.contains('invalid') || lower.contains('expired')) {
        debugPrint('[DetectRepository] Authentication error: $msg\n$st');
        return Left(AuthenticationFailure(msg));
      }

      debugPrint('[DetectRepository] detectWaste error: $msg\n$st');
      return Left(ServerFailure(msg));
    }
  }
}

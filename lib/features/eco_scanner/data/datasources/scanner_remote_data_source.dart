import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/error/exceptions.dart';
import '../../../authentication/data/datasources/auth_local_data_source.dart';
import '../models/product_info_model.dart';

/// Contrato del data source remoto
abstract class ScannerRemoteDataSource {
  /// Obtener información del producto desde el backend
  Future<ProductInfoModel> getProductInfo(String barcode);
}

/// Implementación del data source remoto
class ScannerRemoteDataSourceImpl implements ScannerRemoteDataSource {
  final http.Client client;
  final AuthLocalDataSource authLocalDataSource;
  final String baseUrl;

  ScannerRemoteDataSourceImpl({
    required this.client,
    required this.authLocalDataSource,
    required this.baseUrl,
  });

  @override
  Future<ProductInfoModel> getProductInfo(String barcode) async {
    // TODO: Implementar cuando el backend esté listo
    throw UnimplementedError();
  }
}

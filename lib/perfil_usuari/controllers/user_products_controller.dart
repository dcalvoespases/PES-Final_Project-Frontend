import 'package:flutter/material.dart';
import '../entities/user_product.dart';
import '../services/user_products_service.dart';

class UserProductsController extends ChangeNotifier {
  final UserProductsService productsService;

  UserProductsController(this.productsService);

  List<UserProduct> products = [];
  bool isLoading = false;
  String? error;

  /// Carga los productos activos de un usuario
  Future<void> loadUserProducts(String userId) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final fetchedProducts = await productsService.getUserProducts(userId);

      // Filtramos solo activos por seguridad
      products = fetchedProducts.where((p) => p.isActive).toList();
    } catch (e) {
      error = e.toString();
      products = [];
    }

    isLoading = false;
    notifyListeners();
  }
}

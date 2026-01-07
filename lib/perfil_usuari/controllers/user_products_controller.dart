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
    print('DEBUG [UserProductsController]: Loading products for user $userId');
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final fetchedProducts = await productsService.getUserProducts(userId);
      print('DEBUG [UserProductsController]: Fetched ${fetchedProducts.length} products');

      // Filtramos solo activos por seguridad
      products = fetchedProducts.where((p) => p.isActive).toList();
      print('DEBUG [UserProductsController]: Filtered to ${products.length} active products');
    } catch (e) {
      error = e.toString();
      products = [];
      print('DEBUG [UserProductsController]: Error loading products: $error');
    }

    isLoading = false;
    notifyListeners();
  }
}

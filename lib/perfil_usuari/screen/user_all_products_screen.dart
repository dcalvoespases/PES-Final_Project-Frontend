import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';
import '../controllers/user_products_controller.dart';
import '../widgets/user_products_list.dart';
import 'package:google_fonts/google_fonts.dart';

class UserAllProductsScreen extends StatefulWidget {
  final String userId;

  const UserAllProductsScreen({super.key, required this.userId});

  @override
  State<UserAllProductsScreen> createState() => _UserAllProductsScreenState();
}

class _UserAllProductsScreenState extends State<UserAllProductsScreen> {
  static const Color primaryColor = Color(0xFF4E8138);

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      context.read<UserProductsController>().loadUserProducts(widget.userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final productsCtrl = context.watch<UserProductsController>();
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.allProductsTitle),
        backgroundColor: Colors.white,
        foregroundColor: primaryColor,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: productsCtrl.isLoading
              ? const Center(child: CircularProgressIndicator())
              : productsCtrl.error != null
                  ? Text('${l10n.errorLabel}: ${productsCtrl.error}',
                      style: const TextStyle(color: Colors.red))
                  : productsCtrl.products.isEmpty
                      ? Text(l10n.noProductsActive)
                      : UserProductsList(products: productsCtrl.products),
        ),
      ),
    );
  }
}

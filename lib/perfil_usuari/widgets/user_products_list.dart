import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';
import '../entities/user_product.dart';
import '../entities/user.dart';
import '../screen/user_all_products_screen.dart';
import '../../features/eco_trader/domain/entities/product.dart';
import '../../features/eco_trader/domain/entities/trader_user.dart';
import '../../features/eco_trader/presentation/pages/product_detail_screen.dart';

class UserProductsList extends StatelessWidget {
  final List<UserProduct> products;
  final User? user;

  const UserProductsList({super.key, required this.products, this.user});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (products.isEmpty) {
      return Text(l10n.noProductsActive);
    }

    // Para preview de 4 productos en perfil
    final previewProducts = products.length > 4 ? products.take(4).toList() : products;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...previewProducts.map((prod) {
          return GestureDetector(
            onTap: () {
              // Mapear UserProduct a Product mínimo para el detalle
              final product = Product(
                id: prod.id,
                title: prod.title,
                description: '',
                imageUrl: prod.imageUrl ?? '',
                price: prod.price.toInt(),
                traderId: user?.uid ?? '',
                tradeId: prod.id,
                status: 'pending',
                itemState: 'new',
              );

              final trader = TraderUser(
                id: user?.uid ?? '',
                name: user?.name ?? '',
                username: user?.username ?? '',
                town: '',
                avatarUrl: user?.profilePicture,
                description: null,
                ecoPoints: null,
                productsCount: products.length,
              );

              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ProductDetailScreen(
                    product: product,
                    trader: trader,
                  ),
                ),
              );
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: prod.imageUrl != null
                        ? Image.network(
                            prod.imageUrl!,
                            width: 70,
                            height: 70,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            width: 70,
                            height: 70,
                            color: Colors.grey[300],
                            child: const Icon(Icons.image),
                          ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          prod.title,
                          style: GoogleFonts.montserrat(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                            '${prod.price.toInt()} pts',
                          style: GoogleFonts.montserrat(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF4E8138),
                          ),
                        ),
                      ],
                    ),
                  ),
                  prod.isActive
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : const Icon(Icons.remove_circle, color: Colors.red),
                ],
              ),
            ),
          );
        }).toList(),
        if (products.length > 4)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        UserAllProductsScreen(userId: products.first.id),
                  ),
                );
              },
              child: Text(l10n.showAllProducts),
            ),
          ),
      ],
    );
  }
}

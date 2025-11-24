import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/trader_user.dart';

/// Pantalla de detalle de producto (placeholder)
class ProductDetailScreen extends StatelessWidget {
  final Product product;
  final TraderUser trader;

  const ProductDetailScreen({super.key, required this.product, required this.trader});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(product.title, style: GoogleFonts.montserrat()),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  product.imageUrl,
                  width: double.infinity,
                  height: 220,
                  fit: BoxFit.cover,
                  errorBuilder: (c, e, s) => Container(
                    color: Colors.grey[300],
                    height: 220,
                    child: const Center(child: Icon(Icons.image_not_supported, size: 64)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(product.title, style: GoogleFonts.montserrat(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(
                children: [
                  CircleAvatar(backgroundImage: NetworkImage(trader.avatarUrl)),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(trader.name, style: GoogleFonts.montserrat(fontWeight: FontWeight.w600)),
                      Text(trader.town, style: GoogleFonts.montserrat(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                  const Spacer(),
                  if (product.ecoPoints != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      decoration: BoxDecoration(color: Colors.green.shade700, borderRadius: BorderRadius.circular(8)),
                      child: Text('${product.ecoPoints} pts', style: GoogleFonts.montserrat(color: Colors.white)),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text('Descripción', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(product.description, style: GoogleFonts.montserrat()),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () {
                  // Placeholder action — en el futuro abrir chat/contacto
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Contactar al vendedor')));
                },
                icon: const Icon(Icons.chat),
                label: const Text('Contactar'),
                style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

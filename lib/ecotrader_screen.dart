import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'nav_bar.dart';
import 'app_localizations.dart';

class EcoTraderScreen extends StatelessWidget {
  const EcoTraderScreen({super.key});

  final List<Map<String, String>> products = const [
    {
      'title': 'Manzanas ecológicas',
      'town': 'Girona',
      'image': 'https://i.pravatar.cc/150?img=10',
    },
    {
      'title': 'Zanahorias frescas',
      'town': 'Lleida',
      'image': 'https://i.pravatar.cc/150?img=11',
    },
    {
      'title': 'Queso artesano',
      'town': 'Barcelona',
      'image': 'https://i.pravatar.cc/150?img=12',
    },
    {
      'title': 'Pan integral',
      'town': 'Tarragona',
      'image': 'https://i.pravatar.cc/150?img=13',
    },
    {
      'title': 'Tomates cherry',
      'town': 'Girona',
      'image': 'https://i.pravatar.cc/150?img=14',
    },
    {
      'title': 'Miel natural',
      'town': 'Lleida',
      'image': 'https://i.pravatar.cc/150?img=15',
    },
    {
      'title': 'Lechuga ecológica',
      'town': 'Barcelona',
      'image': 'https://i.pravatar.cc/150?img=16',
    },
    {
      'title': 'Aceite de oliva',
      'town': 'Tarragona',
      'image': 'https://i.pravatar.cc/150?img=17',
    },
  ];

  @override
  Widget build(BuildContext context) {
    const Color backgroundColor = Color(0xFF38A83F);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Center(
          child: Text(
            AppLocalizations.t('ecotrader_title'),
            style: GoogleFonts.montserrat(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: GridView.builder(
          itemCount: products.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, // Dos columnas
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.75, // Ajusta altura aprox
          ),
          itemBuilder: (context, index) {
            final product = products[index];
            return Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                      child: Image.network(
                        product['image']!,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(6.0),
                    child: Column(
                      children: [
                        Text(
                          product['title']!,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.montserrat(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          product['town']!,
                          style: GoogleFonts.montserrat(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: const NavBar(currentScreen: 'trader'),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'nav_bar.dart';
import 'publish_product_screen.dart';
import 'l10n/app_localizations.dart';
import 'product_translations.dart';
import 'locale_controller.dart';
import 'session_manager.dart';
import 'localization_helper.dart';

class EcoTraderScreen extends StatefulWidget {
  const EcoTraderScreen({super.key});

  @override
  State<EcoTraderScreen> createState() => _EcoTraderScreenState();
}

class _EcoTraderScreenState extends State<EcoTraderScreen> {
  final List<Map<String, String>> products = [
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
        leading: IconButton(
          icon: const Icon(Icons.add, color: Colors.white),
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const PublishProductScreen()),
            );
          },
        ),
        title: Center(
          child: Text(
            AppLocalizations.of(context)!.ecotraderTitle,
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
            final pid = product['id'] ?? 'p$index';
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
                        FutureBuilder<Map<String, String>?>(
                          future: ProductTranslationStore.instance.getTranslation(
                            productId: pid,
                            locale: LocaleController.currentLocale.languageCode,
                          ),
                          builder: (context, snapshot) {
                            final has = snapshot.hasData && snapshot.data != null;
                            String displayTitle;
                            if (has) {
                              displayTitle = snapshot.data!['title'] ?? product['title']!;
                            } else if (product.containsKey('titleKey')) {
                              displayTitle = translateKey(context, product['titleKey']!);
                            } else {
                              displayTitle = product['title']!;
                            }
                            return Text(
                              displayTitle,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.montserrat(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            );
                          },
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

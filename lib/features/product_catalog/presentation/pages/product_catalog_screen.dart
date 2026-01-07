import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/product_category.dart';
import '../bloc/product_catalog_bloc.dart';
import '../bloc/product_catalog_event.dart';
import '../bloc/product_catalog_state.dart';

class ProductCatalogScreen extends StatelessWidget {
  const ProductCatalogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Obtener el código de idioma actual
    final locale = Localizations.localeOf(context);
    String languageCode = locale.languageCode;
    
    // Mapear el código de idioma a los valores esperados por la API
    if (languageCode != 'es' && languageCode != 'en' && languageCode != 'ca') {
      languageCode = 'es'; // Default a español si no es uno de los soportados
    }
    
    return BlocProvider(
      create: (_) => sl<ProductCatalogBloc>()..add(LoadCategories(languageCode: languageCode)),
      child: const _ProductCatalogView(),
    );
  }
}

class _ProductCatalogView extends StatefulWidget {
  const _ProductCatalogView();

  @override
  State<_ProductCatalogView> createState() => _ProductCatalogViewState();
}

class _ProductCatalogViewState extends State<_ProductCatalogView> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedContainer;

  final List<Map<String, dynamic>> _containerTypes = [
    {'type': 'PlasticContainer', 'name': 'Plástico', 'color': Color(0xFFFFC107), 'icon': Icons.recycling},
    {'type': 'GlassContainer', 'name': 'Vidrio', 'color': Color(0xFF4CAF50), 'icon': Icons.liquor},
    {'type': 'PaperContainer', 'name': 'Papel', 'color': Color(0xFF2196F3), 'icon': Icons.article},
    {'type': 'OrganicContainer', 'name': 'Orgánico', 'color': Color(0xFF795548), 'icon': Icons.eco},
    {'type': 'TextileContainer', 'name': 'Textil', 'color': Color(0xFF9C27B0), 'icon': Icons.checkroom},
    {'type': 'ElectricContainer', 'name': 'Eléctrico', 'color': Color(0xFFFF5722), 'icon': Icons.power},
    {'type': 'Unrecyclable', 'name': 'Resto', 'color': Color(0xFF607D8B), 'icon': Icons.delete},
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    if (query.isEmpty) {
      context.read<ProductCatalogBloc>().add(ClearSearch());
    } else {
      context.read<ProductCatalogBloc>().add(SearchProductsEvent(query));
    }
  }

  void _onFilterContainer(String? containerType) {
    setState(() => _selectedContainer = containerType);
  }

  @override
  Widget build(BuildContext context) {
    const Color pageBackground = Color(0xFFF5F5F5);
    const Color accentColor = Color(0xFF4E8138);

    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        backgroundColor: pageBackground,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          AppLocalizations.of(context)!.productCatalog,
          style: GoogleFonts.montserrat(
            color: Colors.black,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          // Barra de búsqueda
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearch,
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context)!.searchHint,
                prefixIcon: const Icon(Icons.search, color: accentColor),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _onSearch('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Filtros por contenedor
          SizedBox(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _containerTypes.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text('Todos'),
                      selected: _selectedContainer == null,
                      onSelected: (_) => _onFilterContainer(null),
                      selectedColor: accentColor,
                      labelStyle: TextStyle(
                        color: _selectedContainer == null ? Colors.white : Colors.black,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }

                final container = _containerTypes[index - 1];
                final isSelected = _selectedContainer == container['type'];

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          container['icon'],
                          size: 18,
                          color: isSelected ? Colors.white : container['color'],
                        ),
                        const SizedBox(width: 6),
                        Text(container['name']),
                      ],
                    ),
                    selected: isSelected,
                    onSelected: (_) => _onFilterContainer(container['type']),
                    selectedColor: container['color'],
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.black,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 16),

          // Lista de categorías
          Expanded(
            child: BlocBuilder<ProductCatalogBloc, ProductCatalogState>(
              builder: (context, state) {
                if (state is ProductCatalogLoading) {
                  return const Center(
                    child: CircularProgressIndicator(color: accentColor),
                  );
                }

                if (state is ProductCatalogError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                        const SizedBox(height: 16),
                        Text(
                          state.message,
                          style: GoogleFonts.montserrat(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            final locale = Localizations.localeOf(context);
                            String languageCode = locale.languageCode;
                            if (languageCode != 'es' && languageCode != 'en' && languageCode != 'ca') {
                              languageCode = 'es';
                            }
                            context.read<ProductCatalogBloc>().add(LoadCategories(languageCode: languageCode));
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: accentColor,
                          ),
                          child: Text('Reintentar'),
                        ),
                      ],
                    ),
                  );
                }

                if (state is ProductCatalogLoaded) {
                  // Filtrar localmente por tipo de contenedor si está seleccionado
                  final filteredCategories = _selectedContainer == null
                      ? state.categories
                      : state.categories
                          .where((cat) => cat.containerType == _selectedContainer)
                          .toList();

                  if (filteredCategories.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
                          const SizedBox(height: 16),
                          Text(
                            'No se encontraron productos',
                            style: GoogleFonts.montserrat(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredCategories.length,
                    itemBuilder: (context, index) {
                      return _CategoryCard(category: filteredCategories[index]);
                    },
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final ProductCategory category;

  const _CategoryCard({required this.category});

  Color _getContainerColor() {
    switch (category.containerType) {
      case 'PlasticContainer':
        return const Color(0xFFFFC107);
      case 'GlassContainer':
        return const Color(0xFF4CAF50);
      case 'PaperContainer':
        return const Color(0xFF2196F3);
      case 'OrganicContainer':
        return const Color(0xFF795548);
      case 'TextileContainer':
        return const Color(0xFF9C27B0);
      case 'ElectricContainer':
        return const Color(0xFFFF5722);
      case 'Unrecyclable':
        return const Color(0xFF607D8B);
      default:
        return Colors.grey;
    }
  }

  IconData _getContainerIcon() {
    switch (category.containerType) {
      case 'PlasticContainer':
        return Icons.recycling;
      case 'GlassContainer':
        return Icons.liquor;
      case 'PaperContainer':
        return Icons.article;
      case 'OrganicContainer':
        return Icons.eco;
      case 'TextileContainer':
        return Icons.checkroom;
      case 'ElectricContainer':
        return Icons.power;
      case 'Unrecyclable':
        return Icons.delete;
      default:
        return Icons.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getContainerColor();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(_getContainerIcon(), color: color, size: 28),
        ),
        title: Text(
          category.name,
          style: GoogleFonts.montserrat(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        children: [
          // Descripción
          if (category.description != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: color.withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),
                child: Text(
                  category.description!,
                  style: GoogleFonts.montserrat(
                    fontSize: 14,
                    color: Colors.grey[800],
                    height: 1.5,
                  ),
                ),
              ),
            ),
          // Imagen del producto
          if (category.imageUrl != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  category.imageUrl!,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 200,
                      color: Colors.grey[200],
                      child: Icon(
                        Icons.image_not_supported,
                        size: 48,
                        color: Colors.grey[400],
                      ),
                    );
                  },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      height: 200,
                      color: Colors.grey[100],
                      child: Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                              : null,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

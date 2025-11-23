import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'home_controller.dart';
import 'widgets/map_view.dart';
import 'widgets/eco_site_panel.dart';
import 'widgets/filters_menu.dart';
import 'package:peskaos_front/search_bar.dart';
import 'package:peskaos_front/nav_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with HomeController {
  bool _isSearchBarVisible = false;

  void _toggleSearchBar() {
    setState(() {
      _isSearchBarVisible = !_isSearchBarVisible;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          MapView(
            markers: markers,
            onMapCreated: onMapCreated,
            currentPosition: currentPosition,
            controller: mapController,
            onMapTap: () => setState(() => selectedPoint = null),
          ),

          // Barra de búsqueda (flotante)
          if (_isSearchBarVisible)
            SearchBarWidget(
              onSearch: (text) {
                // Aquí puedes filtrar markers o hacer lo que quieras con el texto
                print("Buscando: $text");
              },
              onClose: _toggleSearchBar,
            ),

          // Botón de abrir búsqueda
          Positioned(
            top: 120,
            right: 16,
            child: FloatingActionButton(
              backgroundColor: Colors.green,
              onPressed: _toggleSearchBar,
              child: const Icon(Icons.search, color: Colors.white),
            ),
          ),

          // Botón filtros
          Positioned(
            top: 60,
            right: 16,
            child: FloatingActionButton(
              backgroundColor: Colors.green,
              onPressed: () => openFilterPanel(context),
              child: const Icon(Icons.filter_list, color: Colors.white),
            ),
          ),

          // Botón idioma
          Positioned(
            top: 60,
            left: 16,
            child: FloatingActionButton(
              heroTag: 'langButton',
              backgroundColor: Colors.green,
              onPressed: () => openLanguageDialog(context),
              child: const Icon(Icons.public, color: Colors.white),
            ),
          ),

          // Panel EcoSite
          EcoSitePanel(
            selectedSite: selectedPoint,
            onClose: () => setState(() => selectedPoint = null),
            openGoogleMapsDirections: openGoogleMapsDirections,
          ),
        ],
      ),
      bottomNavigationBar: NavBar(currentScreen: 'home'),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:peskaos_front/nav_bar.dart';
import 'package:peskaos_front/search_bar.dart';

import 'home_controller.dart';
import 'widgets/eco_site_panel.dart';
import 'widgets/map_view.dart';
import 'widgets/points_list_view.dart';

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
      body: Column(
        children: [
          // Barra superior
          _buildTopBar(),
          
          // Contenido principal (mapa o lista)
          Expanded(
            child: Stack(
              children: [
                // Vista de mapa o lista
                if (isMapView)
                  MapView(
                    markers: markers,
                    onMapCreated: onMapCreated,
                    currentPosition: currentPosition,
                    controller: mapController,
                    onMapTap: () => setState(() => selectedPoint = null),
                  )
                else
                  PointsListView(
                    points: getCurrentPoints(),
                    translateKey: translateKey,
                    onPointTap: (point) {
                      // Primero cambiar a vista de mapa y seleccionar el punto
                      setState(() {
                        selectedPoint = point;
                        isMapView = true;
                      });
                      // Animar la cámara después de que el mapa se haya renderizado
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        Future.delayed(const Duration(milliseconds: 300), () {
                          if (mapController != null && mounted) {
                            mapController!.animateCamera(
                              CameraUpdate.newCameraPosition(
                                CameraPosition(
                                  target: LatLng(point.latitude, point.longitude),
                                  zoom: 16,
                                ),
                              ),
                            );
                          }
                        });
                      });
                    },
                  ),

                // Barra de búsqueda (flotante)
                if (_isSearchBarVisible)
                  SearchBarWidget(
                    onSearch: (text) {
                      searchPoints(text, showMessage: false);
                    },
                    onSubmit: (text) {
                      searchPoints(text, showMessage: true);
                    },
                    onClose: _toggleSearchBar,
                  ),

                // Panel EcoSite (solo en vista de mapa)
                if (isMapView)
                  EcoSitePanel(
                    selectedSite: selectedPoint,
                    onClose: () => setState(() => selectedPoint = null),
                    openGoogleMapsDirections: openGoogleMapsDirections,
                    translateKey: translateKey,
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: const NavBar(currentScreen: 'home'),
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 8,
        left: 16,
        right: 16,
        bottom: 12,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF4E8138),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Botón de idioma a la izquierda
          IconButton(
            onPressed: () => openLanguageDialog(context),
            icon: const Icon(
              Icons.public,
              color: Colors.white,
            ),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withOpacity(0.2),
            ),
          ),
          
          const Spacer(),
          
          // Toggle entre mapa y lista (centrado)
          Container(
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                _buildToggleButton(
                  icon: Icons.map,
                  isSelected: isMapView,
                  onTap: () {
                    if (!isMapView) {
                      setState(() {
                        isMapView = true;
                      });
                    }
                  },
                ),
                _buildToggleButton(
                  icon: Icons.list,
                  isSelected: !isMapView,
                  onTap: () {
                    if (isMapView) {
                      setState(() {
                        isMapView = false;
                      });
                    }
                  },
                ),
              ],
            ),
          ),
          
          const Spacer(),
          
          // Botón de búsqueda
          IconButton(
            onPressed: _toggleSearchBar,
            icon: Icon(
              _isSearchBarVisible ? Icons.close : Icons.search,
              color: Colors.white,
            ),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withOpacity(0.2),
            ),
          ),
          
          const SizedBox(width: 8),
          
          // Botón de filtros
          IconButton(
            onPressed: () => openFilterPanel(context),
            icon: const Icon(
              Icons.filter_list,
              color: Colors.white,
            ),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withOpacity(0.2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleButton({
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1B5E20) : Colors.grey[200],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: isSelected ? Colors.white : Colors.grey[600],
          size: 24,
        ),
      ),
    );
  }
}

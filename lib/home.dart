import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
//import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
//import 'package:url_launcher/url_launcher.dart';
import 'package:peskaos_front/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:peskaos_front/features/profile/presentation/bloc/profile_event.dart';

import 'l10n/app_localizations.dart';
import 'locale_controller.dart';
import 'localization_helper.dart';
// session_manager and ProfileManager replaced by ProfileBloc usage
import 'locations.dart' as locations; // para getRecyclingPoints
import 'nav_bar.dart';
import 'search_bar.dart';

Future<Position> _getUserLocation() async {
  bool serviceEnabled;
  LocationPermission permission;

  // Verifica si el servicio de ubicación está activado
  serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    return Future.error('El servicio de ubicación está desactivado.');
  }

  // Solicita permisos
  permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      return Future.error('Permiso de ubicación denegado');
    }
  }

  if (permission == LocationPermission.deniedForever) {
    return Future.error('Permiso de ubicación denegado permanentemente');
  }

  // Retorna la ubicación actual
  return Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
}

class EcoMapWidget extends StatefulWidget {
  const EcoMapWidget({super.key});

  @override
  State<EcoMapWidget> createState() => _EcoMapWidgetState();
}

class _EcoMapWidgetState extends State<EcoMapWidget> {
  late GoogleMapController mapController;
  Set<Marker> _markers = {};
  locations.RecyclingPoint? _selectedPoint;

  final LatLng _center = const LatLng(41.3891111, 2.11369445);

  // Estilo del mapa para ocultar POIs y elementos por defecto
  static const String _mapStyle = '''
  [
    {
      "featureType": "poi",
      "elementType": "labels",
      "stylers": [{"visibility": "off"}]
    },
    {
      "featureType": "poi.business",
      "stylers": [{"visibility": "off"}]
    }
  ]
  ''';

  Future<void> _onMapCreated(GoogleMapController controller) async {
    mapController = controller;

    // Aplicar estilo al mapa
    mapController.setMapStyle(_mapStyle);

    // Cargar markers de puntos de reciclaje
    try {
      final points = await locations.getRecyclingPoints('barcelona');
      points.addAll(await locations.getRecyclingPoints('navarra'));
      setState(() {
        _markers = points
            .map(
              (p) => Marker(
                markerId: MarkerId(p.recycling_point_id),
                position: LatLng(p.latitude, p.longitude),
                icon: BitmapDescriptor.defaultMarkerWithHue(
                  BitmapDescriptor.hueGreen,
                ),
                consumeTapEvents: true,
                onTap: () {
                  setState(() {
                    _selectedPoint = p;
                    mapController.animateCamera(
                      CameraUpdate.newCameraPosition(
                        CameraPosition(
                          target: LatLng(p.latitude, p.longitude),
                          zoom: 16,
                        ),
                      ),
                    );
                  });
                },
              ),
            )
            .toSet();
      });
    } catch (e) {
      // ignorar error por ahora
    }

    try {
      // Obtener ubicación del usuario
      final position = await _getUserLocation();

      // Centrar el mapa en la ubicación
      mapController.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(position.latitude, position.longitude),
            zoom: 16,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error al obtener la ubicación: $e',
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final cardBottomPosition = bottomPadding > 0
        ? 25.0 + bottomPadding + 6.0
        : 135.0;
    final mapBottomPadding = bottomPadding > 0 ? bottomPadding : 80.0;

    return Stack(
      children: [
        GoogleMap(
          onMapCreated: _onMapCreated,
          initialCameraPosition: CameraPosition(target: _center, zoom: 14.0),
          markers: _markers,
          myLocationEnabled: true,
          myLocationButtonEnabled: true,
          padding: EdgeInsets.only(bottom: mapBottomPadding),
          onTap: (_) {
            // Cerrar el card al tocar el mapa
            setState(() {
              _selectedPoint = null;
            });
          },
        ),
        if (_selectedPoint != null)
          Positioned(
            bottom: cardBottomPosition,
            left: 16,
            right: 52,
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF4E8138),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.recycling,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _selectedPoint!.name,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _selectedPoint!.equipment_type ??
                                    'Tipo desconocido',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey[600],
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () {
                            setState(() {
                              _selectedPoint = null;
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          //Añadir pantalla de más información
                        },
                        icon: const Icon(Icons.info_outline),
                        label: const Text('Ver más información'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4E8138),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isMapSelected = true;
  bool isSiteSelected = false; // Controla si el panel está abierto

  String currentPanel = 'large'; // 'small', 'medium', 'large'
  bool showSearchBar = false;

  // ---------------- Variables para el panel de filtros ----------------
  bool showFilterPanel = false;
  bool openNow = false;
  String? selectedDay;
  String? selectedTime;

  List<String> selectedSiteTypes = [];
  List<String> selectedProductTypes = [];
  List<String> filteredPoints = [];

  List<String> siteTypes = [
    'site_contenedor',
    'site_deixalleria',
    'site_punto_limpio',
  ];
  List<String> productTypes = [
    'product_plastico',
    'product_vidrio',
    'product_papel',
  ];

  double _panelDragDelta = 0.0;
  bool _panelDragHandled = false;

  // ---------------- Variables para búsqueda ----------------
  final TextEditingController _searchController = TextEditingController();
  bool isSearching = false;

  @override
  void initState() {
    super.initState();
    filteredPoints = List.from(siteTypes);
  }

  void _handleSearch(String query) {
    setState(() {
      if (query.isEmpty) {
        filteredPoints = List.from(siteTypes);
      } else {
        filteredPoints = siteTypes
            .where((point) => point.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  void _toggleSearchBar() {
    setState(() {
      showSearchBar = !showSearchBar;
      if (!showSearchBar) {
        // Restaurar la lista cuando se cierra la barra de búsqueda
        filteredPoints = List.from(siteTypes);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    const Color backgroundColor = Color(0xFF4E8138);
    const Color lightGreen = Color(0xFF6CCB6E);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: isSearching
            ? Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      autofocus: true,
                      maxLength: 40,
                      decoration: InputDecoration(
                        hintText: 'Buscar...',
                        counterText: '',
                        hintStyle: const TextStyle(color: Colors.white70),
                        filled: true,
                        fillColor: Colors.white,
                        prefixIcon: const Icon(
                          Icons.search,
                          color: Color(0xFF4E8138),
                        ),
                        contentPadding: const EdgeInsets.symmetric(vertical: 0),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      style: const TextStyle(color: Color(0xFF4E8138)),
                      onChanged: (text) {},
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () {
                      setState(() {
                        isSearching = false;
                        _searchController.clear();
                      });
                    },
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Botón filtro (izquierda)
                  Container(
                    decoration: BoxDecoration(
                      color: lightGreen,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.filter_list, color: Colors.white),
                      onPressed: () {
                        _openFilterPanel(context);
                      },
                    ),
                  ),
                  // Switch mapa/lista (centro)
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => setState(() => isMapSelected = true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: isMapSelected
                                  ? Colors.white
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              AppLocalizations.of(context)!.map,
                              style: TextStyle(
                                color: isMapSelected
                                    ? backgroundColor
                                    : Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => setState(() => isMapSelected = false),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: !isMapSelected
                                  ? Colors.white
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              AppLocalizations.of(context)!.list,
                              style: TextStyle(
                                color: !isMapSelected
                                    ? backgroundColor
                                    : Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Búsqueda y botón de idioma (derecha)
                  Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          setState(() {
                            isSearching = !isSearching;
                            _searchController.clear();
                          });
                        },
                        icon: Icon(
                          isSearching ? Icons.close : Icons.search,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.only(left: 4),
                        decoration: BoxDecoration(
                          color: lightGreen,
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.public, color: Colors.white),
                          onPressed: () => _openLanguageDialog(context),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 300),
              opacity: isSiteSelected ? 0.4 : 1.0,
              child: Center(
                child: isMapSelected
                    ? const EcoMapWidget()
                    : const Icon(Icons.list, size: 180, color: Colors.white54),
              ),
            ),
          ),
          if (showSearchBar)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Material(
                elevation: 4,
                child: SearchBarWidget(
                  onSearch: _handleSearch,
                  onClose: _toggleSearchBar,
                ),
              ),
            ),
          Positioned(
            top: 40,
            right: 16,
            child: IconButton(
              icon: const Icon(Icons.search, color: Colors.white, size: 28),
              onPressed: _toggleSearchBar,
            ),
          ),
          // Botón de idioma colocado justo debajo del botón de búsqueda
          /*Positioned(
            top: 96,
            right: 16,
            child: Container(
              decoration: BoxDecoration(
                color: lightGreen,
                borderRadius: BorderRadius.circular(100),
              ),
              child: IconButton(
                icon: const Icon(Icons.public, color: Colors.white),
                onPressed: () => _openLanguageDialog(context),
              ),
            ),
          ),*/
          /* if (!isSiteSelected)
            Center(
              child: ElevatedButton(
                onPressed: () {
                  setState(() => isSiteSelected = true);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: backgroundColor,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                    child: Text(AppLocalizations.of(context)!.selectSiteButton),
              ),
            ), */
          if (isSiteSelected)
            DraggableScrollableSheet(
              initialChildSize: _getInitialSize(currentPanel),
              minChildSize: 0.32,
              maxChildSize: 0.95,
              snap: true,
              snapSizes: const [0.32, 0.51, 0.95],
              builder: (context, scrollController) {
                return panelWidget(currentPanel, scrollController);
              },
            ),
        ],
      ),
      bottomNavigationBar: const NavBar(currentScreen: 'home'),
    );
  }

  double _getInitialSize(String panel) {
    switch (panel) {
      case 'medium':
        return 0.51;
      case 'large':
        return 0.95;
      default:
        return 0.32;
    }
  }

  void _increasePanel() {
    setState(() {
      if (currentPanel == 'small') {
        currentPanel = 'medium';
      } else if (currentPanel == 'medium')
        currentPanel = 'large';
    });
  }

  void _decreasePanel() {
    setState(() {
      if (currentPanel == 'large') {
        currentPanel = 'medium';
      } else if (currentPanel == 'medium')
        currentPanel = 'small';
    });
  }

  Widget panelWidget(String sizeLabel, ScrollController scrollController) {
    final double fontSizeTitle = sizeLabel == 'small'
        ? 18
        : sizeLabel == 'medium'
        ? 20
        : 22;

    final bool isSmall = sizeLabel == 'small';
    final bool isMedium = sizeLabel == 'medium';
    final bool isLarge = sizeLabel == 'large';

    const double triggerThreshold = 20.0; // píxeles mínimos para activar acción

    final Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppLocalizations.of(context)!.siteNameLabel,
              style: TextStyle(
                fontSize: fontSizeTitle,
                fontWeight: FontWeight.bold,
              ),
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_upward),
                  onPressed: _increasePanel,
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_downward),
                  onPressed: _decreasePanel,
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() => isSiteSelected = false),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(AppLocalizations.of(context)!.recyclingPoint),
            Text(
              AppLocalizations.of(context)!.openNow,
              style: const TextStyle(color: Colors.green),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            ElevatedButton.icon(
              onPressed: () {
                openGoogleMapsDirections(41.389297, 2.113311);
              },
              icon: const Icon(Icons.directions),
              label: Text(AppLocalizations.of(context)!.howToGetThere),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.phone),
              label: Text(AppLocalizations.of(context)!.callLabel),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.language),
              label: Text(AppLocalizations.of(context)!.websiteLabel),
            ),
          ],
        ),
      ],
    );

    // Contenedor principal con GestureDetector
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragUpdate: (details) {
        final atTop = scrollController.hasClients
            ? scrollController.offset <= 0
            : true;
        if (!atTop) return;

        if (details.primaryDelta != null) {
          _panelDragDelta += details.primaryDelta!;

          if (_panelDragHandled) return;

          if (_panelDragDelta <= -triggerThreshold) {
            _panelDragHandled = true;
            _panelDragDelta = 0.0;
            _increasePanel();
          } else if (_panelDragDelta >= triggerThreshold) {
            _panelDragHandled = true;
            _panelDragDelta = 0.0;
            _decreasePanel();
          }
        }
      },
      onVerticalDragEnd: (details) {
        _panelDragDelta = 0.0;
        _panelDragHandled = false;
      },
      child: Container(
        decoration: const BoxDecoration(
          color: Color.fromARGB(255, 196, 241, 201),
          borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
          boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
        ),
        child: isSmall
            ? Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: content,
              )
            : ListView(
                controller: scrollController,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                children: [
                  // Cabecera del panel
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: () {
                            setState(() {
                              selectedSiteTypes.clear();
                              selectedProductTypes.clear();
                              openNow = false;
                              selectedDay = null;
                              selectedTime = null;
                            });
                          },
                          child: Text(
                            AppLocalizations.of(context)!.resetFilters,
                            style: const TextStyle(color: Colors.green),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.green),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),

                  // Contenido del panel
                  content,
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Chip(
                        label: Text(
                          AppLocalizations.of(context)!.productPlastico,
                        ),
                      ),
                      Chip(
                        label: Text(
                          AppLocalizations.of(context)!.productPlastico,
                        ),
                      ),
                      Chip(
                        label: Text(
                          AppLocalizations.of(context)!.productVidrio,
                        ),
                      ),
                      Chip(
                        label: Text(AppLocalizations.of(context)!.productPapel),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  if (isMedium) ...[
                    const Row(
                      children: [
                        Text(
                          'Horario',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        SizedBox(width: 8),
                        Text('Lun-Vie: 9-18, Sab: 10:30-15:30'),
                      ],
                    ),
                  ] else if (isLarge) ...[
                    const Text(
                      'Horario',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Lunes a Viernes: 09:00 - 18:00\nSábados: 10:00 - 14:00',
                    ),
                    const SizedBox(height: 300),
                  ],
                ],
              ),
      ),
    );
  }

  void _openFilterPanel(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.6,
              decoration: const BoxDecoration(
                color: Color(0xFF4E8138),
                borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: () {
                            setModalState(() {
                              selectedSiteTypes.clear();
                              selectedProductTypes.clear();
                              openNow = false;
                              selectedDay = null;
                              selectedTime = null;
                            });
                          },
                          child: const Text(
                            'Restablecer filtros',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                  const Divider(color: Colors.white54, height: 1),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 10),
                          Text(
                            AppLocalizations.of(context)!.typeSite,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            children: siteTypes.map((type) {
                              final isSelected = selectedSiteTypes.contains(
                                type,
                              );
                              return ChoiceChip(
                                label: Text(
                                  translateKey(context, type),
                                  style: const TextStyle(color: Colors.white),
                                ),
                                selected: isSelected,
                                selectedColor: const Color(0xFF4E8138),
                                backgroundColor: const Color(0xFF4E8138),
                                onSelected: (selected) {
                                  setModalState(() {
                                    if (selected) {
                                      selectedSiteTypes.add(type);
                                    } else {
                                      selectedSiteTypes.remove(type);
                                    }
                                  });
                                },
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            AppLocalizations.of(context)!.typeProduct,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            children: productTypes.map((type) {
                              final isSelected = selectedProductTypes.contains(
                                type,
                              );
                              return ChoiceChip(
                                label: Text(
                                  translateKey(context, type),
                                  style: const TextStyle(color: Colors.white),
                                ),
                                selected: isSelected,
                                selectedColor: const Color(0xFF4E8138),
                                backgroundColor: const Color(0xFF4E8138),
                                onSelected: (selected) {
                                  setModalState(() {
                                    if (selected) {
                                      selectedProductTypes.add(type);
                                    } else {
                                      selectedProductTypes.remove(type);
                                    }
                                  });
                                },
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            AppLocalizations.of(context)!.schedule,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                AppLocalizations.of(context)!.openNow,
                                style: const TextStyle(color: Colors.white),
                              ),
                              Switch(
                                value: openNow,
                                onChanged: (val) =>
                                    setModalState(() => openNow = val),
                                activeThumbColor: Colors.white,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Text(
                                AppLocalizations.of(context)!.openOn,
                                style: const TextStyle(color: Colors.white),
                              ),
                              const SizedBox(width: 12),
                              DropdownButton<String>(
                                dropdownColor: const Color(0xFF4E8138),
                                value: selectedDay,
                                hint: Text(
                                  AppLocalizations.of(context)!.dayHint,
                                  style: const TextStyle(color: Colors.white70),
                                ),
                                items:
                                    [
                                          AppLocalizations.of(context)!.monday,
                                          AppLocalizations.of(context)!.tuesday,
                                          AppLocalizations.of(
                                            context,
                                          )!.wednesday,
                                          AppLocalizations.of(
                                            context,
                                          )!.thursday,
                                          AppLocalizations.of(context)!.friday,
                                          AppLocalizations.of(
                                            context,
                                          )!.saturday,
                                          AppLocalizations.of(context)!.sunday,
                                        ]
                                        .map(
                                          (day) => DropdownMenuItem(
                                            value: day,
                                            child: Text(
                                              day,
                                              style: const TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        )
                                        .toList(),
                                onChanged: (val) =>
                                    setModalState(() => selectedDay = val),
                              ),
                              const SizedBox(width: 8),
                              DropdownButton<String>(
                                dropdownColor: const Color(0xFF4E8138),
                                value: selectedTime,
                                hint: Text(
                                  AppLocalizations.of(context)!.timeHint,
                                  style: const TextStyle(color: Colors.white70),
                                ),
                                items:
                                    List.generate(
                                          24,
                                          (i) =>
                                              "${i.toString().padLeft(2, '0')}:00",
                                        )
                                        .map(
                                          (time) => DropdownMenuItem(
                                            value: time,
                                            child: Text(
                                              time,
                                              style: const TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        )
                                        .toList(),
                                onChanged: (val) =>
                                    setModalState(() => selectedTime = val),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _openLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context)!.selectLanguageTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.language),
                title: Text(AppLocalizations.of(context)!.spanish),
                onTap: () async {
                  debugPrint('Language dialog: user tapped Spanish');
                  // Cambiar locale inmediatamente para no bloquear la UI
                  await LocaleController.changeLocale(const Locale('es'));
                  // Dispatch language update via ProfileBloc (handles auth/token internally)
                  try {
                    context.read<ProfileBloc>().add(
                      const UpdateLanguageRequested(language: 'es'),
                    );
                    debugPrint(
                      'Language dialog: dispatched UpdateLanguageRequested(es)',
                    );
                  } catch (e) {
                    debugPrint(
                      'Language dialog: error dispatching language update: $e',
                    );
                  }
                  if (context.mounted) {
                    debugPrint(
                      'Language dialog: closing dialog and navigating to Home (root navigator)',
                    );
                    Navigator.of(context).pop();
                    // Use root navigator to ensure we clear the app routes
                    Navigator.of(
                      context,
                      rootNavigator: true,
                    ).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const HomeScreen()),
                      (route) => false,
                    );
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.language),
                title: Text(AppLocalizations.of(context)!.catalan),
                onTap: () async {
                  print('Language dialog: user tapped Catalan');
                  await LocaleController.changeLocale(const Locale('ca'));
                  try {
                    context.read<ProfileBloc>().add(
                      const UpdateLanguageRequested(language: 'ca'),
                    );
                    print(
                      'Language dialog: dispatched UpdateLanguageRequested(ca)',
                    );
                  } catch (e) {
                    print(
                      'Language dialog: error dispatching language update: $e',
                    );
                  }
                  if (context.mounted) {
                    print(
                      'Language dialog: closing dialog and navigating to Home (root navigator)',
                    );
                    Navigator.of(context).pop();
                    Navigator.of(
                      context,
                      rootNavigator: true,
                    ).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const HomeScreen()),
                      (route) => false,
                    );
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.language),
                title: Text(AppLocalizations.of(context)!.english),
                onTap: () async {
                  print('Language dialog: user tapped English');
                  await LocaleController.changeLocale(const Locale('en'));
                  try {
                    context.read<ProfileBloc>().add(
                      const UpdateLanguageRequested(language: 'en'),
                    );
                    print(
                      'Language dialog: dispatched UpdateLanguageRequested(en)',
                    );
                  } catch (e) {
                    print(
                      'Language dialog: error dispatching language update: $e',
                    );
                  }
                  if (context.mounted) {
                    print(
                      'Language dialog: closing dialog and navigating to Home (root navigator)',
                    );
                    Navigator.of(context).pop();
                    Navigator.of(
                      context,
                      rootNavigator: true,
                    ).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const HomeScreen()),
                      (route) => false,
                    );
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> openGoogleMapsDirections(double destLat, double destLng) async {
    //  try {
    // Obtener ubicación actual del usuario
    final Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    final double userLat = position.latitude;
    final double userLng = position.longitude;

    // Construir URL de Google Maps
    // ignore: unused_local_variable
    final url = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&origin=$userLat,$userLng&destination=$destLat,$destLng&travelmode=driving',
    );
    /*
    // Abrir enlace en navegador o app
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      throw 'No es pot obrir Google Maps';
    }
  } catch (e) {
    print('Error obrint Google Maps: $e');
    */
  }
}

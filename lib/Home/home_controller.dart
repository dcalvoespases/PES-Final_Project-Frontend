import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:peskaos_front/Home/services/location_service.dart';
import 'package:peskaos_front/locations.dart' as locations;
import 'widgets/filters_menu.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:peskaos_front/locale_controller.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';

mixin HomeController<T extends StatefulWidget> on State<T> {
  GoogleMapController? mapController;
  Set<Marker> markers = {};
  Position? currentPosition;
  locations.RecyclingPoint? selectedPoint;
  List<locations.RecyclingPoint> allPoints = [];
  bool isMapView = true; // true = mapa, false = lista


  // Estado de filtros
  List<String> selectedSiteTypes = [];
  List<String> selectedProductTypes = [];
  List<String> selectedRegions = ['barcelona', 'navarra']; // Activadas por defecto
  bool openNow = false;
  String? selectedDay;
  String? selectedTime;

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

  // Tipos de sitio y producto
  List<String> siteTypes = ["site_contenedor", "site_deixalleria", "site_punto_limpio"];
  List<String> productTypes = ["product_plastico", "product_vidrio", "product_papel"];
  List<String> regions = ["barcelona", "navarra"];

  // Función de traducción
  TranslateKey translateKey = (BuildContext context, String key) {
    switch (key) {
      case "site_contenedor":
        return "Contenedor";
      case "site_deixalleria":
        return "Deixalleria";
      case "site_punto_limpio":
        return "Punto limpio";
      case "product_plastico":
        return "Plástico";
      case "product_vidrio":
        return "Vidrio";
      case "product_papel":
        return "Papel";
      case "barcelona":
        return "Barcelona";
      case "navarra":
        return "Navarra";
      default:
        return key;
    }
  };

  @override
  void initState() {
    super.initState();
    loadInitialData();
  }

  Future<void> loadInitialData() async {
    setState(() {});
  }

  void onMapCreated(GoogleMapController controller) async {
    mapController = controller;

    // Aplicar estilo al mapa
    mapController?.setMapStyle(_mapStyle);
    
    // Cargar markers de puntos de reciclaje
    await loadRecyclingPoints();
  }

  // Cargar puntos de reciclaje según las regiones seleccionadas
  Future<void> loadRecyclingPoints() async {
    try {
      List<locations.RecyclingPoint> points = [];
      
      // Cargar puntos solo de las regiones seleccionadas
      for (String region in selectedRegions) {
        final regionPoints = await locations.getRecyclingPoints(region);
        points.addAll(regionPoints);
      }
      
      // Guardar todos los puntos
      allPoints = points;
      
      setState(() {
        markers = points.map((p) => Marker(
          markerId: MarkerId(p.recycling_point_id),
          position: LatLng(p.latitude, p.longitude),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          consumeTapEvents: true,
          onTap: () {
            setState(() {
              selectedPoint = p;
              mapController?.animateCamera(
                CameraUpdate.newCameraPosition(
                  CameraPosition(
                    target: LatLng(p.latitude, p.longitude),
                    zoom: 16,
          ),
        ),
      );
            });
          },
        )).toSet();
      });
    } catch (e) {
      // ignorar error por ahora
    }

    try {
      currentPosition = await LocationService.getCurrentLocation();

      // Centrar el mapa en la ubicación
      if (currentPosition != null) {
        mapController?.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: LatLng(currentPosition!.latitude, currentPosition!.longitude),
              zoom: 16,
            ),
          ),
        );
      }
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

  // FILTROS – usa el widget FiltersMenu
  void openFilterPanel(BuildContext context) {
    showFiltersMenu(
      context,
      selectedSiteTypes: selectedSiteTypes,
      selectedProductTypes: selectedProductTypes,
      selectedRegions: selectedRegions,
      openNow: openNow,
      selectedDay: selectedDay,
      selectedTime: selectedTime,
      siteTypes: siteTypes,
      productTypes: productTypes,
      regions: regions,
      translateKey: translateKey,
      pointsCount: markers.length,
      onChanged: () {
        setState(() {});
        loadRecyclingPoints(); // Recargar puntos cuando cambian las regiones
      },
    );
  }

  void openLanguageDialog(BuildContext context) {
    final loc = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(loc?.selectLanguageTitle ?? 'Select language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(loc?.english ?? 'English'),
              onTap: () async {
                await LocaleController.changeLocale(const Locale('en'));
                Navigator.of(context).pop();
              },
            ),
            ListTile(
              title: Text(loc?.spanish ?? 'Español'),
              onTap: () async {
                await LocaleController.changeLocale(const Locale('es'));
                Navigator.of(context).pop();
              },
            ),
            ListTile(
              title: Text(loc?.catalan ?? 'Català'),
              onTap: () async {
                await LocaleController.changeLocale(const Locale('ca'));
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  // Google Maps externo
  Future<void> openGoogleMapsDirections(double destLat, double destLng) async {
    try {
      final pos = await Geolocator.getCurrentPosition();
      final origin = "${pos.latitude},${pos.longitude}";

      final url = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&origin=$origin&destination=$destLat,$destLng&travelmode=driving'
      );

      if (await canLaunchUrl(url)) {
        await launchUrl(url);
      } else {
        throw 'No es pot obrir Google Maps';
      }
    } catch (e) {
      print('Error obrint Google Maps: $e');
    }
  }

  // Búsqueda de puntos
  Future<void> searchPoints(String query) async {
    if (query.isEmpty) {
      // Si la búsqueda está vacía, recargar todos los puntos de las regiones seleccionadas
      await loadRecyclingPoints();
      return;
    }

    try {
      List<locations.RecyclingPoint> searchResults = [];
      
      // Buscar solo en las regiones seleccionadas
      for (String region in selectedRegions) {
        final regionResults = await locations.searchRecyclingPoints(region, query);
        searchResults.addAll(regionResults);
      }

      setState(() {
        markers = searchResults.map((p) => Marker(
          markerId: MarkerId(p.recycling_point_id),
          position: LatLng(p.latitude, p.longitude),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          consumeTapEvents: true,
          onTap: () {
            setState(() {
              selectedPoint = p;
              mapController?.animateCamera(
                CameraUpdate.newCameraPosition(
                  CameraPosition(
                    target: LatLng(p.latitude, p.longitude),
                    zoom: 16,
                  ),
                ),
              );
            });
          },
        )).toSet();

        // Si hay resultados, centrar el mapa en el primer resultado
        if (searchResults.isNotEmpty) {
          final firstPoint = searchResults.first;
          mapController?.animateCamera(
            CameraUpdate.newCameraPosition(
              CameraPosition(
                target: LatLng(firstPoint.latitude, firstPoint.longitude),
                zoom: 14,
              ),
            ),
          );
        }
      });

      // Mostrar mensaje si no hay resultados
      if (searchResults.isEmpty && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'No s\'han trobat punts de reciclatge amb el nom "$query"',
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.orange,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error en la búsqueda: $e',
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

  // Obtener lista de puntos actualmente mostrados
  List<locations.RecyclingPoint> getCurrentPoints() {
    // Extraer los puntos de los markers actuales
    return markers
        .map((marker) => allPoints.firstWhere(
              (point) => point.recycling_point_id == marker.markerId.value,
              orElse: () => allPoints.first,
            ))
        .toList();
  }

  // Cambiar entre vista de mapa y lista
  void toggleView() {
    setState(() {
      isMapView = !isMapView;
    });
  }
}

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


  // Estado de filtros
  List<String> selectedSiteTypes = [];
  List<String> selectedProductTypes = [];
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
    try {
      final points = await locations.getRecyclingPoints('barcelona');
      points.addAll(await locations.getRecyclingPoints('navarra'));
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
      openNow: openNow,
      selectedDay: selectedDay,
      selectedTime: selectedTime,
      siteTypes: siteTypes,
      productTypes: productTypes,
      translateKey: translateKey,
      onChanged: () => setState(() {}),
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
}

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:peskaos_front/Home/services/location_service.dart';
import 'package:peskaos_front/core/utils/logger.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';
import 'package:peskaos_front/locale_controller.dart';
import 'package:peskaos_front/locations.dart' as locations;
import 'package:url_launcher/url_launcher.dart';

import 'widgets/filters_menu.dart';

mixin HomeController<T extends StatefulWidget> on State<T> {
  GoogleMapController? mapController;
  Set<Marker> markers = {};
  Position? currentPosition;
  locations.RecyclingPoint? selectedPoint;
  List<locations.RecyclingPoint> allPoints = [];
  bool isMapView = true; // true = mapa, false = lista


  // Estado de filtros
  List<String> selectedSiteTypes = [];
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
  List<String> siteTypes = [
    'Recycling_center',
    'Batteries',
    'Medicines_and_packaging',
    'Garden_waste',
    'Clothing_and_footwear',
    'Bulky_waste',
    'Glass_containers',
    'Coffee_capsules',
    'Used_cooking_oil',
    'Household_construction_waste',
    'Community_composting'
  ];
  List<String> regions = ['barcelona', 'navarra'];

  // Función de traducción
  TranslateKey translateKey = (BuildContext context, String key) {
    final localizations = AppLocalizations.of(context)!;
    
    switch (key) {
      // Tipos de sitio (equipment_type)
      case 'Recycling_center':
        return localizations.siteRecyclingCenter;
      case 'Batteries':
        return localizations.siteBatteries;
      case 'Medicines_and_packaging':
        return localizations.siteMedicinesAndPackaging;
      case 'Garden_waste':
        return localizations.siteGardenWaste;
      case 'Clothing_and_footwear':
        return localizations.siteClothingAndFootwear;
      case 'Bulky_waste':
        return localizations.siteBulkyWaste;
      case 'Glass_containers':
        return localizations.siteGlassContainers;
      case 'Coffee_capsules':
        return localizations.siteCoffeeCapsules;
      case 'Used_cooking_oil':
        return localizations.siteUsedCookingOil;
      case 'Household_construction_waste':
        return localizations.siteHouseholdConstructionWaste;
      case 'Community_composting':
        return localizations.siteCommunityComposting;
      
      // Tipos de producto (wasteType)
      case 'Glass':
        return localizations.productGlass;
      case 'Paper':
        return localizations.productPaper;
      case 'Plastic':
        return localizations.productPlastic;
      case 'Organic':
        return localizations.productOrganic;
      case 'General_waste':
        return localizations.productGeneralWaste;
      case 'Textile':
        return localizations.productTextile;
      case 'Electronics':
        return localizations.productElectronics;
      case 'Oil':
        return localizations.productOil;
      case 'Hazardous':
        return localizations.productHazardous;
      
      // Regiones
      case 'barcelona':
        return 'Barcelona';
      case 'navarra':
        return 'Navarra';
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

  Future<void> onMapCreated(GoogleMapController controller) async {
    final bool wasAlreadyCreated = mapController != null;
    mapController = controller;

    // Aplicar estilo al mapa
    mapController?.setMapStyle(_mapStyle);
    
    // Cargar markers de puntos de reciclaje solo si es la primera vez
    if (!wasAlreadyCreated) {
      await loadRecyclingPoints();
    }
  }

  // Función interna que hace la carga con o sin búsqueda
  Future<void> _loadPoints({String? searchQuery, bool centerOnResult = false, bool showMessage = false}) async {
    try {
      if (currentPosition == null) {
        try {
          currentPosition = await LocationService.getCurrentLocation();
        } catch (e) {
          logger.w('No se pudo obtener la ubicación del usuario: $e');
        }
      }
      
      final List<locations.RecyclingPoint> points = [];
      
      // Preparar parámetros de horario
      final bool? isOpenNow = openNow ? true : null;
      DateTime? openAt;
      
      // Si hay día y hora seleccionados, crear DateTime
      if (selectedDay != null && selectedTime != null) {
        try {
          final now = DateTime.now();
          final timeParts = selectedTime!.split(':');
          final hour = int.parse(timeParts[0]);
          final minute = int.parse(timeParts[1]);
          
          // Mapear el día seleccionado al número del día de la semana (1 = Monday, 7 = Sunday)
          final loc = AppLocalizations.of(context);
          int targetWeekday = 1; // Por defecto Monday
          
          if (selectedDay == loc?.monday) {
            targetWeekday = 1;
          } else if (selectedDay == loc?.tuesday) targetWeekday = 2;
          else if (selectedDay == loc?.wednesday) targetWeekday = 3;
          else if (selectedDay == loc?.thursday) targetWeekday = 4;
          else if (selectedDay == loc?.friday) targetWeekday = 5;
          else if (selectedDay == loc?.saturday) targetWeekday = 6;
          else if (selectedDay == loc?.sunday) targetWeekday = 7;
          
          // Calcular cuántos días faltan hasta el día seleccionado
          int daysUntilTarget = (targetWeekday - now.weekday) % 7;
          if (daysUntilTarget < 0) daysUntilTarget += 7;
          
          // Crear la fecha con el día correcto usando add() para manejar cambios de mes/año
          final targetDate = now.add(Duration(days: daysUntilTarget));
          openAt = DateTime(
            targetDate.year,
            targetDate.month,
            targetDate.day,
            hour,
            minute,
          );
        } catch (e) {
          logger.e('Error parseando fecha/hora: $e');
        }
      }
      
      // Cargar puntos de cada región seleccionada
      for (final String region in selectedRegions) {
        // Usar la función unificada con todos los filtros
        final regionPoints = await locations.getRecyclingPointsFiltered(
          region,
          equipmentTypes: selectedSiteTypes.isNotEmpty ? selectedSiteTypes : null,
          searchName: searchQuery,
          isOpenNow: isOpenNow,
          openAt: openAt,
        );
        
        points.addAll(regionPoints);
      }
      
      // Calcular distancia para cada punto si tenemos ubicación actual
      if (currentPosition != null) {
        for (final point in points) {
          point.distance_km = Geolocator.distanceBetween(
            currentPosition!.latitude,
            currentPosition!.longitude,
            point.latitude,
            point.longitude,
          ) / 1000; // Convertir metros a kilómetros
        }
        // Ordenar por distancia (más cercano primero)
        points.sort((a, b) => 
          (a.distance_km ?? double.infinity).compareTo(b.distance_km ?? double.infinity)
        );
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

      // Mostrar mensaje si no hay resultados y es una búsqueda
      if (points.isEmpty && searchQuery != null && searchQuery.isNotEmpty && showMessage && mounted) {
        final hasFilters = selectedSiteTypes.isNotEmpty;
        final localizations = AppLocalizations.of(context)!;
        final message = hasFilters 
          ? localizations.noPointsFoundWithFilters(searchQuery)
          : localizations.noPointsFoundWithName(searchQuery);
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              message,
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.orange,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );
      }

      // Centrar el mapa según el contexto
      if (centerOnResult && points.isNotEmpty) {
        // Si es búsqueda, centrar en el primer resultado
        final firstPoint = points.first;
        mapController?.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: LatLng(firstPoint.latitude, firstPoint.longitude),
              zoom: 14,
            ),
          ),
        );
      } else if (searchQuery == null && selectedPoint == null) {
        // Si no es búsqueda y no hay punto seleccionado, intentar centrar en ubicación actual
        try {
          currentPosition = await LocationService.getCurrentLocation();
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
    } catch (e) {
      // ignorar error por ahora
    }
  }

  // Cargar puntos de reciclaje según las regiones seleccionadas
  Future<void> loadRecyclingPoints() async {
    await _loadPoints();
  }

  // FILTROS – usa el widget FiltersMenu
  void openFilterPanel(BuildContext context) {
    showFiltersMenu(
      context,
      selectedSiteTypes: selectedSiteTypes,
      selectedRegions: selectedRegions,
      openNow: openNow,
      selectedDay: selectedDay,
      selectedTime: selectedTime,
      siteTypes: siteTypes,
      regions: regions,
      translateKey: translateKey,
      getPointsCount: () => markers.length,
      onChanged: () async {
        await loadRecyclingPoints(); // Esperar a que termine de cargar
        if (mounted) setState(() {}); // Forzar actualización
      },
      onOpenNowChanged: (value) {
        openNow = value;
      },
      onSelectedDayChanged: (value) {
        selectedDay = value;
      },
      onSelectedTimeChanged: (value) {
        selectedTime = value;
      },
    );
  }

  void openLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.selectLanguageTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(AppLocalizations.of(context)!.english),
              onTap: () async {
                await LocaleController.changeLocale(const Locale('en'));
                Navigator.of(context).pop();
              },
            ),
            ListTile(
              title: Text(AppLocalizations.of(context)!.spanish),
              onTap: () async {
                await LocaleController.changeLocale(const Locale('es'));
                Navigator.of(context).pop();
              },
            ),
            ListTile(
              title: Text(AppLocalizations.of(context)!.catalan),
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
      final origin = '${pos.latitude},${pos.longitude}';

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
  Future<void> searchPoints(String query, {bool showMessage = false}) async {
    if (query.isEmpty) {
      // Si la búsqueda está vacía, recargar todos los puntos
      await loadRecyclingPoints();
      return;
    }
    
    // Usar la función interna con búsqueda y centrar en resultado
    await _loadPoints(
      searchQuery: query,
      centerOnResult: true,
      showMessage: showMessage,
    );
  }

  // Obtener lista de puntos actualmente mostrados
  List<locations.RecyclingPoint> getCurrentPoints() {
    // Devolver allPoints que ya está ordenado por distancia
    return allPoints;
  }

  // Cambiar entre vista de mapa y lista
  void toggleView() {
    setState(() {
      isMapView = !isMapView;
    });
  }
}

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'nav_bar.dart';
import 'package:geolocator/geolocator.dart';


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
  return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high);
}

class EcoMapWidget extends StatefulWidget {
  const EcoMapWidget({super.key});

  @override
  State<EcoMapWidget> createState() => _EcoMapWidgetState();
}

class _EcoMapWidgetState extends State<EcoMapWidget> {
  late GoogleMapController mapController;

  final LatLng _center = const LatLng(41.3891111, 2.11369445);

  void _onMapCreated(GoogleMapController controller) async {
    mapController = controller;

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
    return GoogleMap(
      onMapCreated: _onMapCreated,
      initialCameraPosition: CameraPosition(
        target: _center,
        zoom: 14.0,
      ),
      myLocationEnabled: true,               
      myLocationButtonEnabled: true,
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

  // ---------------- Variables para el panel de filtros ----------------
  bool showFilterPanel = false;       // Para mostrar/ocultar el panel
  bool openNow = false;               // Switch "Abierto ahora"
  String? selectedDay;                // Día seleccionado en horario
  String? selectedTime;               // Hora seleccionada en horario

  List<String> selectedSiteTypes = [];      // Tipos de sitio seleccionados
  List<String> selectedProductTypes = [];   // Tipos de producto seleccionados

  List<String> siteTypes = ["Contenedor", "Deixalleria", "Punto limpio"];
  List<String> productTypes = ["Plástico", "Vidrio", "Papel"];

  @override
  Widget build(BuildContext context) {
    const Color backgroundColor = Color(0xFF38A83F);
    const Color lightGreen = Color(0xFF6CCB6E);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // 🔽 Botón filtro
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

            // 🔀 Switch Mapa / Lista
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
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: isMapSelected ? Colors.white : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Mapa',
                        style: TextStyle(
                          color: isMapSelected ? backgroundColor : Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => isMapSelected = false),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: !isMapSelected ? Colors.white : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Lista',
                        style: TextStyle(
                          color: !isMapSelected ? backgroundColor : Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 🔍 Botón búsqueda
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.search, color: Colors.white, size: 28),
            ),
          ],
        ),
      ),

      body: Center(
        child: isMapSelected
            ? const EcoMapWidget()
            : const Icon(Icons.list, size: 180, color: Colors.white54),
      ),

      bottomNavigationBar: const NavBar(currentScreen: 'home'),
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
              color: Color(0xFF256D2D),
              borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
            ),
            child: Column(
              children: [
                // Cabecera: restablecer + cruz
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                          "Restablecer filtros",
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

                // Filtros scrollables
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 10),
                        const Text(
                          "Tipo de sitio",
                          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          children: siteTypes.map((type) {
                            final isSelected = selectedSiteTypes.contains(type);
                            return ChoiceChip(
                              label: Text(type, style: const TextStyle(color: Colors.white)),
                              selected: isSelected,
                              selectedColor: Color.fromARGB(255, 48, 143, 55),
                              backgroundColor: const Color(0xFF38A83F),
                              side: const BorderSide(color: Color.fromARGB(0, 255, 255, 255)),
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

                        const Text(
                          "Tipo de producto",
                          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          children: productTypes.map((type) {
                            final isSelected = selectedProductTypes.contains(type);
                            return ChoiceChip(
                              label: Text(type, style: const TextStyle(color: Colors.white)),
                              selected: isSelected,
                              selectedColor: Color.fromARGB(255, 48, 143, 55),
                              backgroundColor: const Color(0xFF38A83F),
                              side: const BorderSide(color: Color.fromARGB(0, 255, 255, 255)),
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

                        const Text(
                          "Horario",
                          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("Abierto ahora", style: TextStyle(color: Colors.white)),
                            Switch(
                              value: openNow,
                              onChanged: (val) => setModalState(() => openNow = val),
                              activeColor: Colors.white,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Text("Abierto en:", style: TextStyle(color: Colors.white)),
                            const SizedBox(width: 12),
                            DropdownButton<String>(
                              dropdownColor: const Color(0xFF2E7D32),
                              value: selectedDay,
                              hint: const Text("Día", style: TextStyle(color: Colors.white70)),
                              items: ["Lunes","Martes","Miércoles","Jueves","Viernes","Sábado","Domingo"]
                                  .map((day) => DropdownMenuItem(
                                        value: day,
                                        child: Text(day, style: const TextStyle(color: Colors.white)),
                                      ))
                                  .toList(),
                              onChanged: (val) => setModalState(() => selectedDay = val),
                            ),
                            const SizedBox(width: 8),
                            DropdownButton<String>(
                              dropdownColor: const Color(0xFF2E7D32),
                              value: selectedTime,
                              hint: const Text("Hora", style: TextStyle(color: Colors.white70)),
                              items: List.generate(24, (i) => "${i.toString().padLeft(2,'0')}:00")
                                  .map((time) => DropdownMenuItem(
                                        value: time,
                                        child: Text(time, style: const TextStyle(color: Colors.white)),
                                      ))
                                  .toList(),
                              onChanged: (val) => setModalState(() => selectedTime = val),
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


}

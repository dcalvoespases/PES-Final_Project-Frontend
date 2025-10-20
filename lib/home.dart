import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'nav_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isMapSelected = true;

  // ---------------- Variables para el panel de filtros ----------------
  bool showFilterPanel = false;
  bool openNow = false;
  String? selectedDay;
  String? selectedTime;

  List<String> selectedSiteTypes = [];
  List<String> selectedProductTypes = [];

  List<String> siteTypes = ["Contenedor", "Deixalleria", "Punto limpio"];
  List<String> productTypes = ["Plástico", "Vidrio", "Papel"];

  // ---------------- Variables para búsqueda ----------------
  final TextEditingController _searchController = TextEditingController();
  bool isSearching = false;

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
                        prefixIcon: const Icon(Icons.search, color: Color(0xFF38A83F)),
                        contentPadding: const EdgeInsets.symmetric(vertical: 0),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      style: const TextStyle(color: Color(0xFF256D2D)),
                      onChanged: (text) {
                        // Lógica futura de búsqueda
                      },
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
                ],
              ),
      ),

      body: Center(
        child: isMapSelected
            ? const Icon(Icons.map, size: 180, color: Colors.white54)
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
                  // Cabecera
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
                          child: const Text("Restablecer filtros", style: TextStyle(color: Colors.white)),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                  const Divider(color: Colors.white54, height: 1),

                  // Filtros
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 10),
                          const Text("Tipo de sitio", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            children: siteTypes.map((type) {
                              final isSelected = selectedSiteTypes.contains(type);
                              return ChoiceChip(
                                label: Text(type, style: const TextStyle(color: Colors.white)),
                                selected: isSelected,
                                selectedColor: const Color.fromARGB(255, 48, 143, 55),
                                backgroundColor: const Color(0xFF38A83F),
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

                          const Text("Tipo de producto", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            children: productTypes.map((type) {
                              final isSelected = selectedProductTypes.contains(type);
                              return ChoiceChip(
                                label: Text(type, style: const TextStyle(color: Colors.white)),
                                selected: isSelected,
                                selectedColor: const Color.fromARGB(255, 48, 143, 55),
                                backgroundColor: const Color(0xFF38A83F),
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

                          const Text("Horario", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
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
                                items: ["Lunes", "Martes", "Miércoles", "Jueves", "Viernes", "Sábado", "Domingo"]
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
                                items: List.generate(24, (i) => "${i.toString().padLeft(2, '0')}:00")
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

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
  bool isSiteSelected = false; // Controla si el panel está abierto

  String currentPanel = 'large'; // 'small', 'medium', 'large'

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
                        prefixIcon:
                            const Icon(Icons.search, color: Color(0xFF38A83F)),
                        contentPadding: const EdgeInsets.symmetric(vertical: 0),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      style: const TextStyle(color: Color(0xFF256D2D)),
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
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color:
                                  isMapSelected ? Colors.white : Colors.transparent,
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
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color:
                                  !isMapSelected ? Colors.white : Colors.transparent,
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
      body: Stack(
        children: [
          // Fondo "mapa"
          Positioned.fill(
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 300),
              opacity: isSiteSelected ? 0.4 : 1.0,
              child: Center(
                child: isMapSelected
                    ? const Icon(Icons.map, size: 180, color: Colors.white54)
                    : const Icon(Icons.list, size: 180, color: Colors.white54),
              ),
            ),
          ),

          // Botón central "Seleccionar sitio"
          if (!isSiteSelected)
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
                child: const Text('Seleccionar sitio'),
              ),
            ),

          // Panel estilo Google Maps
          if (isSiteSelected)
            DraggableScrollableSheet(
              initialChildSize: _getInitialSize(currentPanel),
              minChildSize: 0.1,
              maxChildSize: 0.95,
              snap: true,
              snapSizes: const [0.3, 0.5, 0.95],
              builder: (context, scrollController) {
                Widget panelWidget(String sizeLabel) {
                  double fontSizeTitle = sizeLabel == 'small'
                      ? 18
                      : sizeLabel == 'medium'
                          ? 20
                          : 22;

                  return Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
                      boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Nombre del sitio',
                                style: TextStyle(
                                    fontSize: fontSizeTitle, fontWeight: FontWeight.bold),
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
                                    onPressed: () {
                                      setState(() => isSiteSelected = false);
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        Expanded(
                          child: ListView(
                            controller: scrollController,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            children: [
                              // --- Todo tu contenido original --- 
                              // Tipo de sitio y estado
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: const [
                                  Text('Punto de reciclaje'),
                                  Text('Abierto ahora', style: TextStyle(color: Colors.green)),
                                ],
                              ),
                              const SizedBox(height: 12),
                              // Botones de acción
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  ElevatedButton.icon(
                                      onPressed: () {},
                                      icon: const Icon(Icons.directions),
                                      label: const Text('Cómo llegar')),
                                  const SizedBox(width: 8),
                                  ElevatedButton.icon(
                                      onPressed: () {},
                                      icon: const Icon(Icons.phone),
                                      label: const Text('Llamar')),
                                  const SizedBox(width: 8),
                                  ElevatedButton.icon(
                                      onPressed: () {},
                                      icon: const Icon(Icons.language),
                                      label: const Text('Sitio web')),
                                ],
                              ),
                              const SizedBox(height: 28),
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                children: const [
                                  Chip(label: Text('Ropa')),
                                  Chip(label: Text('Pilas')),
                                  Chip(label: Text('Metales')),
                                  Chip(label: Text('Vidrio')),
                                ],
                              ),
                              const SizedBox(height: 28),
                              const Text(
                                'Horario:',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              const Text(
                                'Lunes a Viernes: 09:00 - 18:00\nSábados: 10:00 - 14:00',
                                style: TextStyle(fontSize: 15),
                              ),
                              const SizedBox(height: 28),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  ElevatedButton(
                                    onPressed: () {},
                                    style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.orange),
                                    child: const Text('Contenedor lleno'),
                                  ),
                                  const SizedBox(width: 12),
                                  ElevatedButton(
                                    onPressed: () {},
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                    child: const Text('Contenedor mal estado'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 300),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                switch (currentPanel) {
                  case 'medium':
                    return panelWidget('medium');
                  case 'large':
                    return panelWidget('large');
                  default:
                    return panelWidget('small');
                }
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
        return 0.5;
      case 'large':
        return 0.95;
      default:
        return 0.3;
    }
  }

  void _increasePanel() {
    setState(() {
      if (currentPanel == 'small') currentPanel = 'medium';
      else if (currentPanel == 'medium') currentPanel = 'large';
    });
  }

  void _decreasePanel() {
    setState(() {
      if (currentPanel == 'large') currentPanel = 'medium';
      else if (currentPanel == 'medium') currentPanel = 'small';
    });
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

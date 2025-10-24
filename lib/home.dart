import 'package:flutter/material.dart';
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

  double _panelDragDelta = 0.0;
  bool _panelDragHandled = false;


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

  Widget panelWidget(String sizeLabel, ScrollController scrollController) {
  double fontSizeTitle = sizeLabel == 'small'
      ? 18
      : sizeLabel == 'medium'
          ? 20
          : 22;

  bool isSmall = sizeLabel == 'small';
  bool isMedium = sizeLabel == 'medium';
  bool isLarge = sizeLabel == 'large';

  const double triggerThreshold = 20.0; // píxeles mínimos para activar acción

  Widget content = Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Nombre del sitio',
            style: TextStyle(fontSize: fontSizeTitle, fontWeight: FontWeight.bold),
          ),
          Row(
            children: [
              IconButton(icon: const Icon(Icons.arrow_upward), onPressed: _increasePanel),
              IconButton(icon: const Icon(Icons.arrow_downward), onPressed: _decreasePanel),
              IconButton(icon: const Icon(Icons.close), onPressed: () => setState(() => isSiteSelected = false)),
            ],
          ),
        ],
      ),
      const SizedBox(height: 8),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: const [
          Text('Punto de reciclaje'),
          Text('Abierto ahora', style: TextStyle(color: Colors.green)),
        ],
      ),
      const SizedBox(height: 12),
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
    ],
  );

  // Contenedor principal con GestureDetector que escucha el drag vertical.
  return GestureDetector(
    behavior: HitTestBehavior.opaque,
    onVerticalDragUpdate: (details) {
      // Evitar errores si no hay clients aún
      final atTop = scrollController.hasClients ? scrollController.offset <= 0 : true;

      // Solo contemplamos gestos cuando el scroll está en la parte superior (evita conflicto con scroll interno)
      if (!atTop) return;

      // Acumular delta (details.primaryDelta es el delta de este update en píxeles)
      if (details.primaryDelta != null) {
        _panelDragDelta += details.primaryDelta!; // positivo = hacia abajo, negativo = hacia arriba

        // Si ya hemos manejado la acción durante este gesto, ignoramos
        if (_panelDragHandled) return;

        // Si se arrastra hacia arriba (delta acumulado negativo suficiente) -> aumentar panel
        if (_panelDragDelta <= -triggerThreshold) {
          _panelDragHandled = true;
          _panelDragDelta = 0.0;
          _increasePanel();
        }
        // Si se arrastra hacia abajo (delta acumulado positivo suficiente) -> disminuir panel
        else if (_panelDragDelta >= triggerThreshold) {
          _panelDragHandled = true;
          _panelDragDelta = 0.0;
          _decreasePanel();
        }
      }
    },
    onVerticalDragEnd: (details) {
      // Reset para el siguiente gesto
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: content,
            )
          : ListView(
              controller: scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              children: [
                content,
                const SizedBox(height: 20),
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
                const SizedBox(height: 20),
                if (isMedium) ...[
                  Row(
                    children: const [
                      Text('Horario', style: TextStyle(fontWeight: FontWeight.bold)),
                      SizedBox(width: 8),
                      Text('Lun-Vie: 9-18, Sab: 10:30-15:30'),
                    ],
                  ),
                ] else if (isLarge) ...[
                  const Text('Horario', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Text('Lunes a Viernes: 09:00 - 18:00\nSábados: 10:00 - 14:00'),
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

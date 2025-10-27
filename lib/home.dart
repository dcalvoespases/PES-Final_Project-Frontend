import 'package:flutter/material.dart';
import 'package:peskaos_front/profile_manager.dart';
import 'nav_bar.dart';
import 'l10n/app_localizations.dart';
import 'localization_helper.dart';
import 'locale_controller.dart';
import 'search_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isMapSelected = true;
  bool showSearchBar = false;

  // ---------------- Variables para el panel de filtros ----------------
  bool showFilterPanel = false;
  bool openNow = false;
  String? selectedDay;
  String? selectedTime;

  List<String> selectedSiteTypes = [];      // Tipos de sitio seleccionados
  List<String> selectedProductTypes = [];   // Tipos de producto seleccionados
  List<String> filteredPoints = [];

  List<String> siteTypes = ["site_contenedor", "site_deixalleria", "site_punto_limpio"];
  List<String> productTypes = ["product_plastico", "product_vidrio", "product_papel"];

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

  void _toggleSearchBar(){
    setState(() {
      showSearchBar = !showSearchBar;
      if(!showSearchBar){
        // Restaurar la lista cuando se cierra la barra de búsqueda
        filteredPoints = List.from(siteTypes);
      }
    });
  }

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
                        hintText: AppLocalizations.of(context)!.searchHint,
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
            : SizedBox(
                height: 56,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Left: filtro
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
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
                    ),

                    // Center top: switch fijo
                    Align(
                      alignment: Alignment.topCenter,
                      child: Container(
                        margin: const EdgeInsets.only(top: 6),
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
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
              AppLocalizations.of(context)!.map,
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
                                  AppLocalizations.of(context)!.list,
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
                    ),

                    // Right: botones idiomas + búsqueda (alineados a la derecha)
                    Align(
                      alignment: Alignment.centerRight,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Espacio pequeño para separarlo del borde
                          const SizedBox(width: 6),
                          // botón búsqueda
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
                          // botón idioma
                          Container(
                            margin: const EdgeInsets.only(left: 4, right: 8),
                            decoration: BoxDecoration(
                              color: lightGreen,
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.public, color: Colors.white),
                              onPressed: () {
                                _openLanguageDialog(context);
                              },
                            ),
                          ),

                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
      body: Stack(
        children: [
          Center(
                child: isMapSelected
                    ? const Icon(Icons.map, size: 180, color: Colors.white54)
                    : const Icon(Icons.list, size: 180, color: Colors.white54),
              ),
          // Barra de búsqueda, visible solo si showSearchBar == true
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
        ],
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
                            setState(() {});
                          },
                          
                          child: Text(AppLocalizations.of(context)!.resetFilters, style: const TextStyle(color: Colors.white)),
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
                          Text(AppLocalizations.of(context)!.typeSite, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            children: siteTypes.map((type) {
                              final isSelected = selectedSiteTypes.contains(type);
                              return ChoiceChip(
                                label: Text(translateKey(context, type), style: const TextStyle(color: Colors.white)),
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

                          Text(AppLocalizations.of(context)!.typeProduct, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            children: productTypes.map((type) {
                              final isSelected = selectedProductTypes.contains(type);
                              return ChoiceChip(
                                label: Text(translateKey(context, type), style: const TextStyle(color: Colors.white)),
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

                          Text(AppLocalizations.of(context)!.schedule, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(AppLocalizations.of(context)!.openNow, style: const TextStyle(color: Colors.white)),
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
                              Text(AppLocalizations.of(context)!.openOn, style: const TextStyle(color: Colors.white)),
                              const SizedBox(width: 12),
                              DropdownButton<String>(
                                dropdownColor: const Color(0xFF2E7D32),
                                value: selectedDay,
                                hint: Text(AppLocalizations.of(context)!.dayHint, style: const TextStyle(color: Colors.white70)),
                                items: [
                                  AppLocalizations.of(context)!.monday,
                                  AppLocalizations.of(context)!.tuesday,
                                  AppLocalizations.of(context)!.wednesday,
                                  AppLocalizations.of(context)!.thursday,
                                  AppLocalizations.of(context)!.friday,
                                  AppLocalizations.of(context)!.saturday,
                                  AppLocalizations.of(context)!.sunday,
                                ].map((day) => DropdownMenuItem(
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
                                hint: Text(AppLocalizations.of(context)!.timeHint, style: const TextStyle(color: Colors.white70)),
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

  void _openLanguageDialog(BuildContext context) async {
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
                onTap: () {
                  LocaleController.changeLocale(const Locale('es'));
                  Navigator.of(context).pop();
                  ProfileManager.sendLanguage('es', SessionManager.getToken());
                },
              ),
              ListTile(
                leading: const Icon(Icons.language),
                title: Text(AppLocalizations.of(context)!.catalan),
                onTap: () {
                  LocaleController.changeLocale(const Locale('ca'));
                  Navigator.of(context).pop();
                  ProfileManager.sendLanguage('ca', SessionManager.getToken());
                },
              ),
              ListTile(
                leading: const Icon(Icons.language),
                title: Text(AppLocalizations.of(context)!.english),
                onTap: () {
                  LocaleController.changeLocale(const Locale('en'));
                  Navigator.of(context).pop();
                  ProfileManager.sendLanguage('en', SessionManager.getToken());
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

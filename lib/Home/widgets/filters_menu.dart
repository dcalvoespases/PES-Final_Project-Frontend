import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';

typedef TranslateKey = String Function(BuildContext, String);

void showFiltersMenu(
  BuildContext context, {
  required List<String> selectedSiteTypes,
  required List<String> selectedProductTypes,
  required List<String> selectedRegions,
  required bool openNow,
  required String? selectedDay,
  required String? selectedTime,
  required List<String> siteTypes,
  required List<String> productTypes,
  required List<String> regions,
  required TranslateKey translateKey,
  required int Function() getPointsCount,
  required Future<void> Function() onChanged,
  required Function(bool) onOpenNowChanged,
  required Function(String?) onSelectedDayChanged,
  required Function(String?) onSelectedTimeChanged,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          return _FiltersMenuContent(
            selectedSiteTypes: selectedSiteTypes,
            selectedProductTypes: selectedProductTypes,
            selectedRegions: selectedRegions,
            initialOpenNow: openNow,
            initialSelectedDay: selectedDay,
            initialSelectedTime: selectedTime,
            siteTypes: siteTypes,
            productTypes: productTypes,
            regions: regions,
            translateKey: translateKey,
            onChanged: () async {
              await onChanged();
              setModalState(() {}); // Actualizar el modal después de cargar
            },
            getPointsCount: getPointsCount,
            onOpenNowChanged: onOpenNowChanged,
            onSelectedDayChanged: onSelectedDayChanged,
            onSelectedTimeChanged: onSelectedTimeChanged,
          );
        },
      );
    },
  );
}

class _FiltersMenuContent extends StatefulWidget {
  final List<String> selectedSiteTypes;
  final List<String> selectedProductTypes;
  final List<String> selectedRegions;
  final List<String> siteTypes;
  final List<String> productTypes;
  final List<String> regions;
  final TranslateKey translateKey;
  final Future<void> Function() onChanged;
  final int Function() getPointsCount;

  final bool initialOpenNow;
  final String? initialSelectedDay;
  final String? initialSelectedTime;
  
  final Function(bool) onOpenNowChanged;
  final Function(String?) onSelectedDayChanged;
  final Function(String?) onSelectedTimeChanged;

  const _FiltersMenuContent({
    required this.selectedSiteTypes,
    required this.selectedProductTypes,
    required this.selectedRegions,
    required this.siteTypes,
    required this.productTypes,
    required this.regions,
    required this.translateKey,
    required this.onChanged,
    required this.getPointsCount,
    required this.initialOpenNow,
    required this.initialSelectedDay,
    required this.initialSelectedTime,
    required this.onOpenNowChanged,
    required this.onSelectedDayChanged,
    required this.onSelectedTimeChanged,
  });

  @override
  State<_FiltersMenuContent> createState() => _FiltersMenuContentState();
}

class _FiltersMenuContentState extends State<_FiltersMenuContent> {

  static const Color backgroundColor = Color(0xFFF5F5F5);
  static const Color buttonColor = Color(0xFF1B5E20);
  static const Color logoColor = Color(0xFF4E8138);
  static const Color boxColor = Color(0xFF639D4A);
  static const Color darkColor = Color(0xFF14240F);

  late bool openNow;
  String? selectedDay;
  String? selectedTime;

  @override
  void initState() {
    super.initState();
    openNow = widget.initialOpenNow;
    selectedDay = widget.initialSelectedDay;
    selectedTime = widget.initialSelectedTime;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: const BoxDecoration(
        color: backgroundColor,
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
                    setState(() {
                      widget.selectedSiteTypes.clear();
                      widget.selectedProductTypes.clear();
                      widget.selectedRegions.clear();
                      widget.selectedRegions.addAll(['barcelona', 'navarra']); // Reactivar por defecto
                      openNow = false;
                      selectedDay = null;
                      selectedTime = null;
                    });
                    widget.onOpenNowChanged(false);
                    widget.onSelectedDayChanged(null);
                    widget.onSelectedTimeChanged(null);
                    widget.onChanged();
                  },
                  child: Text(AppLocalizations.of(context)!.resetFilters,
                      style: const TextStyle(color: darkColor, fontWeight: FontWeight.w600, fontSize: 16)),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: logoColor,),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          const Divider(color: buttonColor, height: 1),

          // Contador de puntos
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: logoColor,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.location_on,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  '${widget.getPointsCount()} ${widget.getPointsCount() == 1 ? AppLocalizations.of(context)!.foundPoint : AppLocalizations.of(context)!.foundPoints}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),

                  // ---------- REGIONES ----------
                  Text(
                    AppLocalizations.of(context)!.areas,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: buttonColor,
                        fontSize: 17,),
                  ),
                  const SizedBox(height: 10),

                  Wrap(
                    spacing: 8,
                    children: widget.regions.map((region) {
                      final isSelected = widget.selectedRegions.contains(region);
                      return ChoiceChip(
                        label: Text(
                          widget.translateKey(context, region),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                        ),
                        selected: isSelected,
                        selectedColor:
                             buttonColor,
                        backgroundColor: logoColor,
                        checkmarkColor: Colors.white,
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              widget.selectedRegions.add(region);
                            } else {
                              widget.selectedRegions.remove(region);
                            }
                          });
                          widget.onChanged();
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 20),

                  // ---------- TIPO DE SITIO ----------
                  Text(
                    AppLocalizations.of(context)!.typeSite,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: buttonColor,
                        fontSize: 17),
                  ),
                  const SizedBox(height: 10),

                  Wrap(
                    spacing: 8,
                    children: widget.siteTypes.map((type) {
                      final isSelected = widget.selectedSiteTypes.contains(type);
                      return ChoiceChip(
                        label: Text(
                          widget.translateKey(context, type),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                        ),
                        selected: isSelected,
                        selectedColor:
                            buttonColor,
                        backgroundColor: logoColor,
                        checkmarkColor: Colors.white,
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              widget.selectedSiteTypes.add(type);
                            } else {
                              widget.selectedSiteTypes.remove(type);
                            }
                          });
                          widget.onChanged();
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 20),

                  // ---------- TIPO DE PRODUCTO ----------
                  Text(
                    AppLocalizations.of(context)!.typeProduct,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: buttonColor,
                        fontSize: 17),
                  ),

                  const SizedBox(height: 10),

                  Wrap(
                    spacing: 8,
                    children: widget.productTypes.map((type) {
                      final isSelected = widget.selectedProductTypes.contains(type);
                      return ChoiceChip(
                        label: Text(
                          widget.translateKey(context, type),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                        ),
                        selected: isSelected,
                        selectedColor:
                            buttonColor,
                        backgroundColor: logoColor,
                        checkmarkColor: Colors.white,
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              widget.selectedProductTypes.add(type);
                            } else {
                              widget.selectedProductTypes.remove(type);
                            }
                          });
                          widget.onChanged();
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 20),

                  // ---------- HORARIO ----------
                  Text(
                    AppLocalizations.of(context)!.schedule,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: buttonColor,
                        fontSize: 17),
                  ),
                  const SizedBox(height: 10),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.openNow,
                        style: const TextStyle(color: buttonColor, fontWeight: FontWeight.w700),
                      ),
                      Switch(
                        value: openNow,
                        onChanged: (val) {
                          setState(() => openNow = val);
                          widget.onOpenNowChanged(val);
                          widget.onChanged();
                        },
                        activeThumbColor: buttonColor,
                      ),
                    ],
                  ),

                  const SizedBox(height: 5),

                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Text(
                              AppLocalizations.of(context)!.openOn,
                              style: const TextStyle(color: buttonColor, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(width: 12),

                            // Día
                            DropdownButton<String>(
                              dropdownColor: buttonColor,
                              value: selectedDay,
                              hint: Text(
                                AppLocalizations.of(context)!.dayHint,
                                style: const TextStyle(color: buttonColor, fontWeight: FontWeight.w600),
                              ),
                              items: [
                                AppLocalizations.of(context)!.monday,
                                AppLocalizations.of(context)!.tuesday,
                                AppLocalizations.of(context)!.wednesday,
                                AppLocalizations.of(context)!.thursday,
                                AppLocalizations.of(context)!.friday,
                                AppLocalizations.of(context)!.saturday,
                                AppLocalizations.of(context)!.sunday,
                              ]
                                  .map((day) => DropdownMenuItem(
                                        value: day,
                                        child: Text(day,
                                            style: const TextStyle(
                                                color: Colors.white, fontWeight: FontWeight.w600)),
                                      ))
                                  .toList(),
                              onChanged: (val) {
                                setState(() => selectedDay = val);
                                widget.onSelectedDayChanged(val);
                                widget.onChanged();
                              },
                            ),

                            const SizedBox(width: 8),

                            // Hora
                            DropdownButton<String>(
                              dropdownColor: buttonColor,
                              value: selectedTime,
                              hint: Text(
                                AppLocalizations.of(context)!.timeHint,
                                style: const TextStyle(color: buttonColor, fontWeight: FontWeight.w600),
                              ),
                              items: List.generate(
                                24,
                                (i) => "${i.toString().padLeft(2, '0')}:00",
                              )
                                  .map((time) => DropdownMenuItem(
                                        value: time,
                                        child: Text(time,
                                            style: const TextStyle(
                                                color: Colors.white, fontWeight: FontWeight.w600)),
                                      ))
                                  .toList(),
                              onChanged: (val) {
                                setState(() => selectedTime = val);
                                widget.onSelectedTimeChanged(val);
                                widget.onChanged();
                              },
                            ),
                          ],
                        ),
                      ),
                      
                      // Botón para limpiar "Open On"
                      if (selectedDay != null || selectedTime != null)
                        IconButton(
                          icon: const Icon(Icons.clear, color: darkColor),
                          onPressed: () {
                            setState(() {
                              selectedDay = null;
                              selectedTime = null;
                            });
                            widget.onSelectedDayChanged(null);
                            widget.onSelectedTimeChanged(null);
                            widget.onChanged();
                          },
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
  }
}

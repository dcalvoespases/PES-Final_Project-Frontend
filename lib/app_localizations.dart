import 'locale_controller.dart';

class AppLocalizations {
  // Simple mapa de traducciones; clave -> idioma -> texto
  static const Map<String, Map<String, String>> _localizedValues = {
    'select_language_title': {
      'es': 'Seleccionar idioma',
      'ca': 'Selecciona idioma',
      'en': 'Select language',
    },
    'spanish': {'es': 'Español', 'ca': 'Castellà', 'en': 'Spanish'},
    'catalan': {'es': 'Català', 'ca': 'Català', 'en': 'Catalan'},
    'english': {'es': 'English', 'ca': 'English', 'en': 'English'},
    'search_hint': {'es': 'Buscar...', 'ca': 'Cercar...', 'en': 'Search...'},
    'reset_filters': {'es': 'Restablecer filtros', 'ca': 'Restablir filtres', 'en': 'Reset filters'},
    'type_site': {'es': 'Tipo de sitio', 'ca': 'Tipus de lloc', 'en': 'Site type'},
    'type_product': {'es': 'Tipo de producto', 'ca': 'Tipus de producte', 'en': 'Product type'},
    'schedule': {'es': 'Horario', 'ca': 'Horari', 'en': 'Schedule'},
    'open_now': {'es': 'Abierto ahora', 'ca': 'Obert ara', 'en': 'Open now'},
    'open_on': {'es': 'Abierto en:', 'ca': 'Obert en:', 'en': 'Open on:'},
    'day_hint': {'es': 'Día', 'ca': 'Dia', 'en': 'Day'},
    'time_hint': {'es': 'Hora', 'ca': 'Hora', 'en': 'Time'},
    'map': {'es': 'Mapa', 'ca': 'Mapa', 'en': 'Map'},
    'list': {'es': 'Lista', 'ca': 'Llista', 'en': 'List'},
    // Site types
    'site_contenedor': {'es': 'Contenedor', 'ca': 'Contenidor', 'en': 'Container'},
    'site_deixalleria': {'es': 'Deixalleria', 'ca': 'Deixalleria', 'en': 'Recycling center'},
    'site_punto_limpio': {'es': 'Punto limpio', 'ca': 'Punt net', 'en': 'Clean point'},
    // Product types
    'product_plastico': {'es': 'Plástico', 'ca': 'Plàstic', 'en': 'Plastic'},
    'product_vidrio': {'es': 'Vidrio', 'ca': 'Vidre', 'en': 'Glass'},
    'product_papel': {'es': 'Papel', 'ca': 'Paper', 'en': 'Paper'},
  };

  static String t(String key) {
  final locale = LocaleController.currentLocale.languageCode;
    final map = _localizedValues[key];
    if (map == null) return key;
    return map[locale] ?? map['es']!;
  }
}

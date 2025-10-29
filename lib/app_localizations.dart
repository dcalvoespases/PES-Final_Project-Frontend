import 'locale_controller.dart';

class AppLocalizations {
  // Simple mapa de traducciones; clave -> idioma -> texto
  static const Map<String, Map<String, String>> _localizedValues = {
    // App general
    'app_title': {'es': 'EcoMap', 'ca': 'EcoMap', 'en': 'EcoMap'},
    'login': {'es': 'Inicia sesión', 'ca': "Inicia sessió", 'en': 'Log in'},
    'register': {'es': "Regístrate", 'ca': "Registra\'t", 'en': 'Register'},
    'continue_with_google': {'es': 'Continúa con Google', 'ca': 'Continua amb Google', 'en': 'Continue with Google'},
    'continue_without_login': {'es': 'Continuar sin iniciar sesión', 'ca': 'Continua sense iniciar sessió', 'en': 'Continue without login'},

    // Login / Register
    'username_hint': {'es': 'Nombre de usuario', 'ca': 'Nom d\'usuari', 'en': 'Username'},
    'password_hint': {'es': 'Contraseña', 'ca': 'Contrasenya', 'en': 'Password'},
    'fill_all_fields': {'es': 'Rellena todos los campos para continuar.', 'ca': 'Omple tots els camps per continuar.', 'en': 'Please fill all fields to continue.'},

    // Register specific
    'full_name': {'es': 'Nombre completo', 'ca': 'Nom complet', 'en': 'Full name'},
    'email': {'es': 'Correo electrónico', 'ca': 'Correu electrònic', 'en': 'Email'},
    'repeat_password': {'es': 'Repetir contraseña', 'ca': 'Repetir contrasenya', 'en': 'Repeat password'},
    'accept_terms': {'es': 'Acepto los términos y condiciones', 'ca': 'Accepto els termes i condicions', 'en': 'I accept the terms and conditions'},
    'password_length': {'es': 'La contraseña debe tener entre 5 y 20 caracteres.', 'ca': 'La contrasenya ha de tenir entre 5 i 20 caràcters.', 'en': 'Password must be between 5 and 20 characters.'},
    'passwords_no_match': {'es': 'Las contraseñas no coinciden.', 'ca': 'Les contrasenyes no coincideixen.', 'en': 'Passwords do not match.'},
    'accept_terms_required': {'es': 'Debes aceptar los términos y condiciones.', 'ca': "Has d\'acceptar els termes i condicions.", 'en': 'You must accept the terms and conditions.'},
    'user_registered': {'es': 'Usuario registrado correctamente!', 'ca': 'Usuari registrat correctament!', 'en': 'User registered successfully!'},

    // Profile / Logout
    'profile': {'es': 'Perfil', 'ca': 'Perfil', 'en': 'Profile'},
    'edit_soon': {'es': '¡Función de edición próximamente!', 'ca': 'Funció d\'edició pròximament!', 'en': 'Edit function coming soon!'},
    'logout': {'es': 'Cerrar sesión', 'ca': 'Tancar sessió', 'en': 'Log out'},
    'confirm_logout': {'es': '¿Estás seguro de que quieres cerrar la sesión?', 'ca': 'Estàs segur que vols tancar la sessió?', 'en': 'Are you sure you want to log out?'},
    'cancel': {'es': 'Cancelar', 'ca': 'Cancel·lar', 'en': 'Cancel'},
    'confirm_logout_yes': {'es': 'Sí, cerrar sesión', 'ca': 'Sí, tancar sessió', 'en': 'Yes, log out'},
    'logout_button': {'es': 'Cerrar sesión', 'ca': 'Tanca sessió', 'en': 'Log out'},

    // Other screens
    'scanner_title': {'es': 'Eco-Scanner', 'ca': 'Eco-Scanner', 'en': 'Eco-Scanner'},
    'scanner_placeholder': {'es': 'Aquí irá la funcionalidad de escaneo de productos 📷', 'ca': 'Aquí anirà la funcionalitat d\'escaneig de productes 📷', 'en': 'Scanner functionality will go here 📷'},
    'ecotrader_title': {'es': 'EcoTrader', 'ca': 'EcoTrader', 'en': 'EcoTrader'},
    'chats_title': {'es': 'EcoChats', 'ca': 'EcoChats', 'en': 'EcoChats'},

    // Weekdays
    'monday': {'es': 'Lunes', 'ca': 'Dilluns', 'en': 'Monday'},
    'tuesday': {'es': 'Martes', 'ca': 'Dimarts', 'en': 'Tuesday'},
    'wednesday': {'es': 'Miércoles', 'ca': 'Dimecres', 'en': 'Wednesday'},
    'thursday': {'es': 'Jueves', 'ca': 'Dijous', 'en': 'Thursday'},
    'friday': {'es': 'Viernes', 'ca': 'Divendres', 'en': 'Friday'},
    'saturday': {'es': 'Sábado', 'ca': 'Dissabte', 'en': 'Saturday'},
    'sunday': {'es': 'Domingo', 'ca': 'Diumenge', 'en': 'Sunday'},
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

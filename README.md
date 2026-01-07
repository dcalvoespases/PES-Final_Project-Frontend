# peskaos_front

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.



## PRIOR EXECUTION

Para que las traducciones funcionen **automáticamente** en Flutter, **todo texto traducible debe estar en los archivos `.arb`**, y en tu código Flutter solo debes usar *keys* de localización, **nunca texto literal**.

# ✅ 1. Inserta el texto en los archivos `.arb`

A lib/l10n tenim els fitxer app_car.arb, app_en.arb, app_es.arb que contenen els textos estàtics en català, anglès i castellà, respectivament.

Quan vulguem traduir un text, afegirem una entrada al JSON de cada app_*.arb. ABANS D'AFEGIR L'ENTRADA, MIREM SI HI HA UNA LABEL JA PER AQUELL TEXT EN QUALSEVOL DELS FITXERS

En tu carpeta:

```
lib/l10n/
  app_en.arb
  app_es.arb
  app_ca.arb
```

Cada `.arb` tiene las mismas claves, pero con traducciones distintas:

### Ejemplo (`app_en.arb`)

```json
{
  "@@locale": "en",
  "login_title": "Log in",
  "welcome_message": "Welcome to EcoMap!"
}
```

### Ejemplo (`app_es.arb`)

```json
{
  "@@locale": "es",
  "login_title": "Iniciar sesión",
  "welcome_message": "¡Bienvenido a EcoMap!"
}
```

### Ejemplo (`app_ca.arb`)

```json
{
  "@@locale": "ca",
  "login_title": "Iniciar sessió",
  "welcome_message": "Benvingut a EcoMap!"
}
```

⚠️ Importante:
**La clave (`login_title`, `welcome_message`) debe ser EXACTAMENTE la misma en todos los idiomas.**

---

# ✅ 2. Usar los textos traducidos en tu código Flutter

En lugar de hacer esto ❌:

```dart
Text("Iniciar sesión");
```

Debes hacer esto ✔️:

```dart
Text(AppLocalizations.of(context)!.login_title);
Text(AppLocalizations.of(context)!.welcome_message);
```

Así Flutter selecciona automáticamente el idioma correcto según el idioma del sistema

➡️ **todos los widgets que usen `AppLocalizations.of(context)` se actualizan automáticamente.**

# ✅ 3. Flutter generará automáticamente el getter

Un cop vulgeum executar l'aplicació, abans de fer flutter run, per generar la traducció, guardem els fitxer i executem:

    flutter pub get
    flutter gen-l10n
    ...
    flutter run


Flutter generará en `app_localizations.dart`:

```dart
String get login_title;
String get welcome_message;
```

## GENERAR EL APK

1. Pon los archivos keystore.jks y key.properties en android/app/ y android/ respectivamente

2. Ejecuta en terminal los siguientes comandos:
- flutter clean
- flutter pub get
- flutter build apk ---release

3. El apk se generará en la carpeta build/app/outputs/flutter-apk/app-release.apk

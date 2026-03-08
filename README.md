# EcoMap Front-end ♻️ (`peskaos_front`)

**EcoMap** es el cliente móvil desarrollado con **Flutter** para una plataforma integral de reciclaje y sostenibilidad, diseñada específicamente para las regiones de **Navarra** y **Barcelona**. La aplicación permite a los usuarios localizar puntos limpios, gestionar recompensas (EcoPoints), escanear residuos y participar en una comunidad de intercambio sostenible (EcoTrader).

---

## 🛠️ Stack Tecnológico y Versiones

Este proyecto utiliza las siguientes tecnologías y versiones principales:

* **Framework**: Flutter `^3.9.2`
* **Gestión de Estado**: Flutter BLoC `^8.1.3`
* **Inyección de Dependencias**: Get It `^7.6.4`
* **Base de Datos Local**: Sqflite `^2.3.3+1`
* **Comunicación en Tiempo Real**: Socket.io Client `^2.0.0`
* **Red y API**: Dio `^5.3.3`
* **Servicios Cloud**: Firebase (Auth, Core, Messaging)
* **Versión del Proyecto**: `1.0.0+1`

---

## ⚙️ Configuración del Entorno (.env)

El proyecto requiere variables de entorno para su correcto funcionamiento. Copia el archivo `.env.example` y renómbralo a `.env` en la raíz del proyecto, definiendo los siguientes valores:

* `JWT_SECRET`: Clave secreta para la verificación de tokens.
* `AI_SERVICE_API_KEY`: API Key para el servicio de inteligencia artificial de escaneo.
* `apiIP`: Dirección IP del servidor backend.
* `apiIPPort`: Puerto del servidor backend.

---

## 🌍 Localización y Traducciones

El proyecto soporta **Castellano**, **Catalán** e **Inglés**. Los textos se gestionan mediante archivos `.arb` en `lib/l10n/`.

**Reglas de oro:**
1.  **Nunca usar texto literal**: Usa siempre `AppLocalizations.of(context)!.tu_clave`.
2.  **Regenerar traducciones**: Cada vez que añadas una clave nueva en los archivos `.arb`, ejecuta:
    ```bash
    flutter gen-l10n
    ```

---

## 🏃 Cómo ejecutar el proyecto en Terminal

Sigue estos pasos para compilar y lanzar la aplicación:

1.  **Limpiar la build anterior:**
    ```bash
    flutter clean
    ```
2.  **Obtener dependencias:**
    ```bash
    flutter pub get
    ```
3.  **Generar código automático (Modelos y Traducciones):**
    ```bash
    flutter gen-l10n
    flutter pub run build_runner build --delete-conflicting-outputs
    ```
4.  **Ejecutar en modo debug:**
    ```bash
    flutter run
    ```

---

## 🧪 Guía de Testing - Historial de Trades

Esta sección detalla cómo verificar el correcto funcionamiento del **Historial de Intercambios (Trades)** en el perfil del usuario.

### 1. Navegación
1. Abre la app y navega al menú principal.
2. Selecciona **"Perfil"**.
3. Desplázate hacia abajo hasta la sección **"Historial de Trades"**.

### 2. Verificación de Filtros
Debes validar que los tres tabs de filtro funcionan correctamente:
* **Completado**: Muestra trades finalizados con éxito. (Log esperado: `🟢 UserTradeHistoryService.getCompletedTrades`).
* **Pendiente**: Muestra trades en espera. (Log esperado: `🟡 UserTradeHistoryService.getPendingTrades`).
* **Cancelado**: Muestra trades anulados. (Log esperado: `🔴 UserTradeHistoryService.getCancelledTrades`).

### 3. Checklist de Validación Visual
* [ ] Aparece el contador de items en cada tab (ej: "Completado (5)").
* [ ] Se muestra el estado del item ("Nuevo", "Poco usado", "Muy usado", "Mal estado").
* [ ] Los EcoPoints de cada transacción se visualizan correctamente.
* [ ] Si una categoría está vacía, aparece un mensaje descriptivo y un icono centrado.

---

**Desarrollado para fomentar la sostenibilidad y la economía circular. 🌍**
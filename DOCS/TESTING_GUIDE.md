# 🧪 Guía de Testing - Historial de Trades

## Pre-requisitos

- ✅ Flutter SDK instalado
- ✅ Proyecto compilado sin errores
- ✅ Token de autenticación válido
- ✅ Backend disponible y funcionando

---

## 🚀 Pasos para Testing

### 1. Compilar y Ejecutar la App

```bash
# Limpiar build anterior
flutter clean

# Obtener dependencias
flutter pub get

# Ejecutar en modo debug
flutter run
```

### 2. Navegar al Perfil

```
1. Abre la app
2. Navega al menú principal
3. Selecciona "Perfil" o "PerfilUsuari"
4. Desplázate hacia abajo a la sección "Historial de Trades"
```

### 3. Verificar Visualmente

**Deberías ver:**
- ✅ 3 tabs de filtro: "Completado", "Pendiente", "Cancelado"
- ✅ Contador de items en cada tab (ej: "Completado (5)")
- ✅ Iconos y colores correspondientes
- ✅ Lista de productos según el filtro seleccionado

**Estructura esperada:**

```
┌─────────────────────────────────────────┐
│  ✅ Completed (3) | ⏳ Pending (2) | ❌ Cancelled (1) │
├─────────────────────────────────────────┤
│  ┌─────────────────────────────────────┐ │
│  │ [Imagen]  Producto 1               │ │
│  │           "Muy usado" • 50 EcoPoints│ │
│  └─────────────────────────────────────┘ │
│  ┌─────────────────────────────────────┐ │
│  │ [Imagen]  Producto 2               │ │
│  │           "Nuevo" • 100 EcoPoints   │ │
│  └─────────────────────────────────────┘ │
└─────────────────────────────────────────┘
```

---

## 📋 Casos de Prueba

### Caso 1: Filtro Completados
**Acción:** Hace clic en tab "Completado"
**Resultado esperado:**
- [ ] Se muestran solo los trades con estado `completed`
- [ ] El tab está resaltado
- [ ] El contador muestra el número correcto

**Logs esperados:**
```
═══════════════════════════════════════════════════════════
🟢 UserTradeHistoryService.getCompletedTrades
═══════════════════════════════════════════════════════════
✅ Trades completados obtenidos: {N}
```

---

### Caso 2: Filtro Pendientes
**Acción:** Hace clic en tab "Pendiente"
**Resultado esperado:**
- [ ] Se muestran solo los trades con estado `pending`
- [ ] El tab está resaltado
- [ ] El contador muestra el número correcto

**Logs esperados:**
```
═══════════════════════════════════════════════════════════
🟡 UserTradeHistoryService.getPendingTrades
═══════════════════════════════════════════════════════════
✅ Trades pendientes obtenidos: {N}
```

---

### Caso 3: Filtro Cancelados
**Acción:** Hace clic en tab "Cancelado"
**Resultado esperado:**
- [ ] Se muestran solo los trades con estado `cancelled`
- [ ] El tab está resaltado
- [ ] El contador muestra el número correcto

**Logs esperados:**
```
═══════════════════════════════════════════════════════════
🔴 UserTradeHistoryService.getCancelledTrades
═══════════════════════════════════════════════════════════
✅ Trades cancelados obtenidos: {N}
```

---

### Caso 4: Sin Trades en Categoría
**Acción:** Navega a una categoría vacía
**Resultado esperado:**
- [ ] Se muestra mensaje vacío
- [ ] Ícono grande y centrado
- [ ] Texto descriptivo

**Ejemplo:**
```
      ⭕
      
  No hay trades pendientes
```

---

### Caso 5: Estados del Producto
**Acción:** Observa los productos en cualquier categoría
**Resultado esperado:**
- [ ] Se muestra el estado del item:
  - "Nuevo"
  - "Poco usado"
  - "Muy usado"
  - "Mal estado"
- [ ] EcoPoints mostrados correctamente

---

## 🔍 Verificar Logs de Consola

### En VS Code o Terminal

Abre la consola de Flutter y busca estos logs:

#### Logs Esperados (Éxito)

```
🚀 PostsService.fetchUserTradesByStatus - OBTENIENDO TRADES DEL USUARIO
   Status: completed

🌐 URL: {api_url}/api/publications/trades/user/{username}/completed

✅ Trades completados obtenidos: 5
```

#### Logs de Error (Problema)

```
❌ Error al obtener trades completados: {error}

⚠️ No hay token de autenticación

❌ No se pudo obtener el identificador del usuario actual
```

---

## 🐛 Troubleshooting

### Problema: No aparecen trades

**Posibles causas:**
1. ❌ Token inválido o expirado
2. ❌ Endpoint no devuelve datos
3. ❌ Usuario no tiene trades

**Soluciones:**
```
1. Verificar que estés autenticado
   → Mira si puedes ver otros datos del perfil

2. Revisar logs de error
   → Busca "❌ Error" en la consola

3. Comprobar conectividad
   → ¿La app tiene acceso a internet?

4. Verificar endpoint manualmente
   → curl -H "Authorization: Bearer {token}" \
     https://api.peskaos.com/api/publications/trades/user/{username}/completed
```

---

### Problema: Error de compilación

**Posibles causas:**
1. ❌ Falta import de `PostsService`
2. ❌ Versión de Dart incompatible
3. ❌ Dependencia no instalada

**Soluciones:**
```bash
# 1. Limpiar y reinstalar
flutter clean
flutter pub get

# 2. Actualizar Dart
flutter upgrade

# 3. Verificar imports
# En user_trade_history_service.dart:
# import 'package:peskaos_front/features/eco_trader/data/posts_service.dart';
```

---

### Problema: Texto traducido no aparece

**Posibles causas:**
1. ❌ Clave faltante en `l10n.yaml`
2. ❌ Traducciones no regeneradas

**Soluciones:**
```bash
# Regenerar localizaciones
flutter gen-l10n

# Limpiar cache de build
flutter clean
flutter pub get
flutter run
```

---

## 📊 Datos de Prueba Recomendados

Para testing, es útil tener datos en el backend:

### Backend (SQL o Prisma)

```sql
-- Crear trades de prueba
INSERT INTO Publication (
  id, title, description, client_id, status, created_at
) VALUES
  ('trade-1', 'Laptop Vieja', 'Dell Inspiron 2020', 'user-1', 'completed', NOW()),
  ('trade-2', 'Monitor LG', 'Monitor 24 pulgadas', 'user-1', 'pending', NOW()),
  ('trade-3', 'Teclado Roto', 'Teclado USB', 'user-1', 'cancelled', NOW());
```

---

## ✅ Checklist de Validación

- [ ] App compila sin errores
- [ ] Perfil carga correctamente
- [ ] Sección de Trades aparece
- [ ] 3 tabs visibles y clickeables
- [ ] Contadores correctos
- [ ] Trades completos aparecen ✅ verde
- [ ] Trades pendientes aparecen ⏳ naranja
- [ ] Trades cancelados aparecen ❌ rojo
- [ ] Estados de items mostrados ("Nuevo", "Poco usado", etc.)
- [ ] EcoPoints mostrados correctamente
- [ ] Mensajes vacíos aparecen cuando no hay datos
- [ ] Logs de éxito en consola
- [ ] No hay logs de error
- [ ] Rendimiento acceptable (< 1 segundo de carga)

---

## 🎯 Métricas de Éxito

### Performance
- ⏱️ Tiempo de carga inicial: < 1 segundo
- ⏱️ Cambio de filtro: < 300 ms (instantáneo)
- 📱 Uso de RAM: < 50 MB

### Funcionalidad
- ✅ 100% de trades cargados correctamente
- ✅ Estados mostrados correctamente
- ✅ Filtros funcionan sin fallos
- ✅ Sin crashes o errores

### UI/UX
- ✅ Diseño consistente
- ✅ Texto legible
- ✅ Iconos claros
- ✅ Responsive en diferentes tamaños

---

## 📞 Contacto para Reportar Problemas

Si encuentras problemas durante el testing:

1. **Documentar el error:**
   - Paso exacto que causa el error
   - Logs de consola (copiar y pegar)
   - Device/emulador utilizado
   - Versión de Flutter

2. **Crear reporte:**
   ```
   Título: [BUG] Historial de Trades - {breve descripción}
   
   Pasos para reproducir:
   1. ...
   2. ...
   
   Resultado esperado: ...
   Resultado actual: ...
   
   Logs:
   {copiar logs}
   ```

---

## 🎉 ¡Listo para Testing!

Ejecuta la app y verifica que todo funcione correctamente. Los logs detallados te ayudarán a identificar cualquier problema.

**¡Buen testing! 🚀**


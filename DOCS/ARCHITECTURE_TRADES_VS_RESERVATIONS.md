# 📚 Arquitectura Final: Historial de Trades vs Reservas

---

## 🎯 Conceptos Clave

### TRADES (Publicaciones)
- **Qué son:** Productos que el usuario ha **publicado** para vender/intercambiar
- **Usuario:** El que publica es el PRODUCTOR
- **Endpoints:** `/api/publications/trades/user/{username}/{status}`
- **Uso:** Ver MIS productos publicados

### RESERVAS (Solicitudes)
- **Qué son:** Solicitudes que el usuario ha **hecho** para comprar/intercambiar productos
- **Usuario:** El que solicita es el COMPRADOR
- **Endpoints:** `/api/reservations`
- **Uso:** Ver MIS solicitudes hechas a otros

---

## 🏗️ Arquitectura del Historial

```
┌─────────────────────────────────────────────────────┐
│                    USUARIO                          │
├─────────────────────────────────────────────────────┤
│ Como PRODUCTOR:                                     │
│  - Publica productos (TRADES)                       │
│  - Ve: /api/publications/trades/user/{username}/...  │
│  - Mostrar: "Mis productos" (no implementado)       │
│                                                      │
│ Como COMPRADOR:                                    │
│  - Hace solicitudes (RESERVAS)                      │
│  - Ve: /api/reservations                            │
│  - Mostrar: "Mi historial de solicitudes" ✅        │
└─────────────────────────────────────────────────────┘
```

---

## 📊 Historial del Usuario (RESERVAS)

### Estructura de Datos

```
Reserva = {
  reservation_id: "07c71d1d-4916-4e45-8d88-c3da0b214e25",
  trade_id: "b5f18255-5c16-4171-89f3-068c2a99e04a",
  client_id: "Dm22yDRfXHOEsNCS4hIVXoErEo83",  ← Usuario que solicita
  confirmed: false,  ← ESTADO CLAVE
  rejected: false,   ← ESTADO DE RECHAZO (si existe)
  reservation_date: "2026-01-08T00:25:55.063Z",
  trade: {
    trade_id: "b5f18255-5c16-4171-89f3-068c2a99e04a",
    points_price: 5,
    item_state: "New",
    publication: {
      publication_id: "3c5e4fbb-2040-4777-b4ee-601aa2f2a766",
      title: "prodRch",
      client_id: "cCdiZzTyoPe7p7pJHGzoQDGe0zP2"  ← Propietario
    }
  }
}
```

---

## 🔄 Flujo de Estados

```
Usuario hace solicitud
    ↓
Reserva creada: { confirmed: false, rejected: false }
    ↓
┌─────────────────────────────────────────────────────┐
│ PENDING 🟡                                          │
│ - Usuario espera respuesta                         │
│ - Aparece en historial como "Pendiente"            │
│ - Propietario ve esta solicitud en sus "Solicitudes" │
└─────────────────────────────────────────────────────┘
    ↓
    ├─ Propietario ACEPTA
    │  ↓
    │  Reserva: { confirmed: true }
    │  ↓
    │  ┌──────────────────────────────────────────────┐
    │  │ COMPLETED ✅                               │
    │  │ - Solicitud aceptada                        │
    │  │ - Aparece como "Completado"                │
    │  └──────────────────────────────────────────────┘
    │
    └─ Propietario RECHAZA
       ↓
       Reserva: { rejected: true } o { confirmed: false, status: 'rejected' }
       ↓
       ┌──────────────────────────────────────────────┐
       │ CANCELLED ❌                                 │
       │ - Solicitud rechazada                       │
       │ - Aparece como "Cancelado"                  │
       └──────────────────────────────────────────────┘
```

---

## 📱 UI: Historial de Solicitudes

```
Perfil → Historial de Trades

┌─────────────────────────────────────────────────────┐
│ ✅ Completados (2) │ 🟡 Pendientes (3) │ ❌ Cancelados (1) │
├─────────────────────────────────────────────────────┤
│                                                      │
│ PENDIENTES ACTIVOS:                               │
│ ┌──────────────────────────────────────────────────┐ │
│ │ prodRch                 Nuevo • 5 EcoPoints     │ │
│ │ Status: Pendiente (awaiting owner)              │ │
│ │ Solicitado: 8 ene, 2026                         │ │
│ └──────────────────────────────────────────────────┘ │
│ ┌──────────────────────────────────────────────────┐ │
│ │ prodAcp                Nuevo • 10 EcoPoints    │ │
│ │ Status: Pendiente (awaiting owner)              │ │
│ │ Solicitado: 8 ene, 2026                         │ │
│ └──────────────────────────────────────────────────┘ │
│                                                      │
└─────────────────────────────────────────────────────┘
```

---

## 🔧 Métodos en PostsService

### 1. fetchUserReservationsByStatus(isConfirmed)

**Parámetro:** `isConfirmed: true` → Completados | `isConfirmed: false` → Pendientes

```dart
// Obtener COMPLETADAS
await fetchUserReservationsByStatus(isConfirmed: true)
  // GET /api/reservations
  // Filtra: where(confirmed: true)
  // Retorna: List<Product>

// Obtener PENDIENTES  
await fetchUserReservationsByStatus(isConfirmed: false)
  // GET /api/reservations
  // Filtra: where(confirmed: false)
  // Retorna: List<Product>
```

### 2. fetchUserCancelledReservations()

**Parámetro:** Ninguno

```dart
// Obtener CANCELADAS
await fetchUserCancelledReservations()
  // GET /api/reservations
  // Filtra: where(rejected: true) o where(status: 'cancelled')
  // Retorna: List<Product>
```

### 3. _mapReservationToProduct(reservation, confirmed)

**Función:** Convierte una reserva a formato Product

```dart
// Entrada: Reserva JSON
{
  reservation_id: "...",
  confirmed: false,
  trade: { ... }
}

// Salida: Product
Product(
  id: publication_id,
  status: confirmed ? 'completed' : 'pending',
  ...
)
```

---

## 🎯 UserTradeHistoryService

```dart
class UserTradeHistoryService {
  // Completadas: confirmed: true
  Future<List<UserProduct>> getCompletedTrades() async
    → fetchUserReservationsByStatus(isConfirmed: true)
  
  // Pendientes: confirmed: false
  Future<List<UserProduct>> getPendingTrades() async
    → fetchUserReservationsByStatus(isConfirmed: false)
  
  // Canceladas: rejected o status: cancelled
  Future<List<UserProduct>> getCancelledTrades() async
    → fetchUserCancelledReservations()
}
```

---

## 📋 Endpoints Utilizados

### GET /api/reservations
**Propósito:** Obtener todas las reservas del usuario actual

```
Request:
  GET https://api.peskaos.com/api/reservations
  Headers:
    Authorization: Bearer {token}
    Content-Type: application/json

Response:
  {
    "data": [
      {
        "reservation_id": "...",
        "confirmed": false,        ← CLAVE
        "trade": { ... },
        ...
      },
      ...
    ]
  }
```

---

## ✅ Verificación de Implementación

- ✅ `fetchUserReservationsByStatus()` implementado
- ✅ `fetchUserCancelledReservations()` implementado
- ✅ `_mapReservationToProduct()` implementado
- ✅ UserTradeHistoryService usa reservas, no trades
- ✅ No hay errores de compilación
- ✅ Logging completo con emojis

---

## 🚀 Para Probar

```bash
# 1. Compilar
flutter run

# 2. Navegar a Perfil

# 3. Desplazarse a "Historial de Trades"

# 4. Verificar que aparecen:
#    - Pendientes: ✅ (tus solicitudes en espera)
#    - Completadas: ✅ (solicitudes aceptadas)
#    - Canceladas: ✅ (solicitudes rechazadas)
```

---

## 📝 Notas Importantes

### Para el Backend
Si el endpoint `/api/reservations` no devuelve todas las reservas o no tiene el campo `rejected`:
- Verificar que devuelva un estado de rechazo
- Campos posibles: `rejected`, `cancelled`, `status`
- Actualizar `fetchUserCancelledReservations()` si la lógica es diferente

### Para el Frontend
- El historial ahora muestra **RESERVAS** (solicitudes), no TRADES (publicaciones)
- Las tres categorías son mutuamente excluyentes
- Si se necesita ver "Mis productos publicados", crear un endpoint separado

---

## 📚 Referencias

- **RFC:** https://peskaos-back-staging-0028.up.railway.app/api/reservations
- **Logs de ejemplo:** Ver TESTING_GUIDE.md
- **Documentación técnica:** Ver TRADE_HISTORY_COMPLETE.md


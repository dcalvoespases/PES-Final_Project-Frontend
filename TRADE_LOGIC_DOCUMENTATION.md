# Documentación de Lógica de Reservas en EcoTrader

## Estado Actual de Implementación

### 1. **Cuando un Cliente (albareb004) solicita un Producto**

#### Flujo esperado:
1. Cliente hace clic en "Reservar" en `ProductDetailScreen`
2. Se crea una reserva mediante `TradeService.createReservation()`
3. La reserva se crea con `confirmed: false` (Pending)
4. En el perfil del cliente → Historial de Trades → Pendientes
   - Debe mostrarse el producto con estado "Pendiente de aceptación"

#### Ubicación del código:
- **Crear reserva**: `lib/features/eco_trader/data/trade_service.dart` → `createReservation()`
- **Ver reservas pendientes**: `lib/perfil_usuari/services/user_trade_history_service.dart` → `getPendingTrades()`
- **Ver en perfil**: `lib/perfil_usuari/` (widgets/pantallas del historial)

---

### 2. **Cuando el Autor (aut1) Acepta la Solicitud**

#### Flujo esperado:
1. El autor ve la solicitud en "Solicitudes recibidas" de EcoTrader
2. Hace clic en "Aceptar"
3. Se llama a `PATCH /api/reservations/{reservationId}` con `confirmed: true`
4. La reserva cambia a `confirmed: true` (Completed)
5. En el perfil del cliente → Historial de Trades → Completados
   - El producto aparece con estado "Completado"

#### Ubicación del código:
- **Ver solicitudes recibidas**: `lib/perfil_usuari/services/user_trade_history_service.dart` → `getReceivedRequests()`
- **Aceptar solicitud**: Falta implementar endpoint PATCH
- **Ver en historial**: `lib/perfil_usuari/` (widgets/pantallas del historial)

---

### 3. **Cuando el Autor (aut1) Rechaza la Solicitud**

#### Flujo esperado:
1. El autor ve la solicitud en "Solicitudes recibidas" de EcoTrader
2. Hace clic en "Rechazar"
3. Se llama a `DELETE /api/reservations/{reservationId}/cancel`
4. La reserva es cancelada
5. En el perfil del cliente → Historial de Trades → Cancelados
   - El producto aparece con estado "Cancelado"

#### Ubicación del código:
- **Rechazar solicitud**: Falta implementar lógica de cancelación
- **Ver cancelados**: `lib/perfil_usuari/services/user_trade_history_service.dart` → `getCancelledTrades()`
- **Ver en historial**: `lib/perfil_usuari/` (widgets/pantallas del historial)

---

## Tareas Pendientes

### En Frontend:
- [ ] Verificar que `getPendingTrades()` filtra correctamente las reservas
- [ ] Verificar que `getCompletedTrades()` filtra correctamente las reservas completadas
- [ ] Verificar que `getCancelledTrades()` obtiene las reservas canceladas
- [ ] Implementar método para obtener solicitudes RECIBIDAS en EcoTrader
- [ ] Agregar botones "Aceptar" y "Rechazar" en solicitudes recibidas
- [ ] Implementar llamadas a endpoints para aceptar/rechazar solicitudes

### En Backend (según Swagger):
- `POST /api/reservations/create` → Crear reserva ✓
- `PATCH /api/reservations/{reservationId}` → Confirmar/aceptar reserva
- `DELETE /api/reservations/{reservationId}/cancel` → Cancelar reserva
- Los endpoints de GET funcionan correctamente

---

## Estados de una Reserva

| Estado | Field `confirmed` | Ubicación en Perfil | Acción |
|--------|------------------|-------------------|--------|
| **Pending** (Pendiente) | `false` | Historial → Pendientes | El autor puede aceptar o rechazar |
| **Completed** (Completado) | `true` | Historial → Completados | Puede valorar |
| **Cancelled** (Cancelado) | N/A | Historial → Cancelados | Rechazado por el autor |

---

## Archivos Modificados Recientemente

1. **user_trade_history_service.dart**
   - Agregado: `getReceivedRequests()` para obtener solicitudes recibidas
   - Agregado: `_parseReceivedRequest()` para parsear solicitudes recibidas

2. **user_product.dart**
   - Agregado: campos `clientName` y `clientId` para identificar quién solicita

3. **product_detail_screen.dart**
   - Mejorado: manejo de errores al crear reserva
   - Agregado: lógica para obtener `tradeId` real desde el backend

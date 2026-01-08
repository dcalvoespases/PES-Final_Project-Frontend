# 🔍 Guía de Debugging - Historial de Trades Vacío

Se han agregado logs muy detallados para debuggear por qué las reservas no aparecen. **Ejecuta la app y navega al perfil**, luego busca estos logs:

---

## 📋 Flujo Esperado de Logs

### 1️⃣ PASO 1: Carga del Historial

```
═══════════════════════════════════════════════════════════
🟡 UserTradeHistoryService.getPendingTrades
═══════════════════════════════════════════════════════════
1️⃣  Llamando a fetchUserReservationsByStatus(isConfirmed: false)...
```

**Qué buscar:**
- ✅ Si NO ves esto → Problema en el controlador/UI (no se llama al método)
- ✅ Si SÍ ves esto → Continúa al siguiente paso

---

### 2️⃣ PASO 2: Obtener ID del Usuario

```
🔍 _getCurrentUserId - OBTENIENDO ID DEL USUARIO ACTUAL
   ✅ Token obtenido
   🌐 URL: https://peskaos-back-production.up.railway.app/api/users/me
   📥 Status: 200
   📦 Body decodificado: {...}
   📋 Data extraída: {uid: "Dm22yDRfXHOEsNCS4hIVXoErEo83", ...}
   🔍 Buscando ID en:
      - uid: Dm22yDRfXHOEsNCS4hIVXoErEo83
      - user_id: null
      - id: null
   ✅ ID del usuario obtenido: Dm22yDRfXHOEsNCS4hIVXoErEo83
```

**Qué buscar:**
- ✅ ¿El ID obtenido es `Dm22yDRfXHOEsNCS4hIVXoErEo83`? (Tu usuario)
- ❌ Si es NULL → Problema con `/api/users/me` o token inválido
- ❌ Si es diferente → Problema de autenticación

---

### 3️⃣ PASO 3: Obtener Reservas del Backend

```
════════════════════════════════════════════════════════════════
🚀 PostsService.fetchUserReservationsByStatus - OBTENIENDO RESERVAS DEL USUARIO
   Estado: PENDING (confirmed=false)
════════════════════════════════════════════════════════════════
✅ Token obtenido
✅ Usuario actual ID: Dm22yDRfXHOEsNCS4hIVXoErEo83
🌐 URL: https://peskaos-back-production.up.railway.app/api/reservations
📥 Response Status: 200
📦 Body decodificado (primeros 500 chars): {"data": [{"reservation_id": "38df1b57...", ...
📦 Total de reservas obtenidas: X
```

**Qué buscar:**
- ✅ Status 200 → Endpoint responde correctamente
- ❌ Status 400/401/403 → Problema de autenticación o permisos
- ❌ Status 404 → Endpoint no existe
- ⚠️ "Total de reservas obtenidas: 0" → **El endpoint devuelve vacío** → PROBLEMA

---

### 4️⃣ PASO 4: Detalles de Cada Reserva

```
📋 DETALLES DE CADA RESERVA:
   [0] Reserva 1:
       client_id: Dm22yDRfXHOEsNCS4hIVXoErEo83
       confirmed: false
       reservation_id: 38df1b57-8a17-4bec-86b1-139f9b64da3a
   [1] Reserva 2:
       client_id: Dm22yDRfXHOEsNCS4hIVXoErEo83
       confirmed: false
       reservation_id: 512617d0-dc24-461f-a6ef-116a509cd103
```

**Qué buscar:**
- ✅ ¿Ves tus 2 reservas con `client_id: Dm22yDRfXHOEsNCS4hIVXoErEo83`?
- ❌ Si no aparecen → El backend no las devuelve
- ❌ Si el `client_id` es diferente → Las reservas son de otro usuario

---

### 5️⃣ PASO 5: Aplicar Filtros

```
🔍 APLICANDO FILTROS:
   Filtro 1: client_id == Dm22yDRfXHOEsNCS4hIVXoErEo83
   Filtro 2: confirmed == false

   Evaluando reserva:
      client_id: "Dm22yDRfXHOEsNCS4hIVXoErEo83" (esperado: "Dm22yDRfXHOEsNCS4hIVXoErEo83")
      confirmed: false (esperado: false)
      ¿client_id coincide?: true
      ¿confirmed coincide?: true
      ✅ RESULTADO: true

   Evaluando reserva:
      client_id: "Dm22yDRfXHOEsNCS4hIVXoErEo83" (esperado: "Dm22yDRfXHOEsNCS4hIVXoErEo83")
      confirmed: false (esperado: false)
      ¿client_id coincide?: true
      ¿confirmed coincide?: true
      ✅ RESULTADO: true
```

**Qué buscar:**
- ✅ "RESULTADO: true" para ambas → Los filtros funcionan correctamente
- ❌ "RESULTADO: false" → Los filtros no pasan (cliente_id o confirmed no coinciden)

---

### 6️⃣ PASO 6: Resultado Final

```
════════════════════════════════════════════════════════════════
✅ Reservas filtradas (confirmed=false, client=Dm22yDRfXHOEsNCS4hIVXoErEo83): 2
════════════════════════════════════════════════════════════════

📦 _mapReservationToProduct - MAPEANDO RESERVA A PRODUCTO
   Entrada: {reservation_id: "38df1b57...", ...}
   📤 Product mapeado:
      id: 6933aecb-08ef-400c-9323-a68eb12d22eb
      title: prodAcp
      status: pending
      price: 10

📦 _mapReservationToProduct - MAPEANDO RESERVA A PRODUCTO
   Entrada: {reservation_id: "512617d0...", ...}
   📤 Product mapeado:
      id: 3c5e4fbb-2040-4777-b4ee-601aa2f2a766
      title: prodRch
      status: pending
      price: 5

2️⃣  Respuesta de PostsService: 2 productos
   [0] prodAcp (status: pending)
   [1] prodRch (status: pending)
3️⃣  Mapeados a UserProduct: 2 items
```

**Qué buscar:**
- ✅ "Reservas filtradas: 2" → Excelente, los filtros funcionan
- ✅ "2 productos" → Se mapearon correctamente
- ✅ Los títulos y precios están presentes
- ❌ Si dice 0 → Los filtros eliminaron todas las reservas

---

## 🔧 Posibles Problemas y Soluciones

### Problema 1: "Total de reservas obtenidas: 0"

**Causa:** El endpoint `/api/reservations` devuelve vacío

**Solución:**
- Verifica que las reservas se crearon en el backend (puedes verlo en tus logs de creación)
- El endpoint podría no devolver las reservas del usuario autenticado
- Contacta al backend para que devuelva las reservas correctamente

---

### Problema 2: "client_id coincide?: false"

**Causa:** El `client_id` de la reserva no coincide con tu ID

**Solución:**
- Verifica que el ID obtenido de `/api/users/me` es correcto
- Verifica que el `client_id` de la reserva en el backend es correcto
- El backend podría estar guardando IDs diferentes

---

### Problema 3: "confirmed coincide?: false" (cuando esperas false)

**Causa:** El campo `confirmed` tiene un valor inesperado

**Solución:**
- El backend está devolviendo `confirmed: true` cuando debería ser `false`
- Las reservas no se están guardando con el estado correcto

---

### Problema 4: "Reservas filtradas: 0" pero "Total de reservas obtenidas: 2"

**Causa:** Ambas condiciones del filtro no se cumplen simultáneamente

**Solución:**
- Revisar los logs de evaluación individual
- Uno de los filtros está fallando

---

## 📝 Pasos para Debuggear

1. **Ejecuta la app:**
   ```bash
   flutter run
   ```

2. **Navega al Perfil:**
   - Abre la app
   - Ve a tu perfil
   - Desplázate a "Historial de Trades"

3. **Busca los logs:**
   - En la consola de Flutter, busca por "🟡" o "UserTradeHistoryService"
   - Sigue el flujo de logs desde arriba

4. **Copia los logs relevantes:**
   - Desde "🔍 _getCurrentUserId" hasta "3️⃣  Mapeados a UserProduct"

5. **Proporciona los logs:**
   - Si hay problemas, proporciona los logs completos para análisis

---

## ✅ Logs Clave a Buscar

| Log | Significa |
|-----|-----------|
| `✅ ID del usuario obtenido: Dm22yDRfXHOEsNCS4hIVXoErEo83` | Tu ID es correcto |
| `📦 Total de reservas obtenidas: 2` | Se obtuvieron 2 reservas |
| `✅ Reservas filtradas (confirmed=false): 2` | Los 2 filtros pasaron |
| `2️⃣  Respuesta de PostsService: 2 productos` | Se devolvieron 2 productos |
| `3️⃣  Mapeados a UserProduct: 2 items` | Se mapearon correctamente |

---

## 🚀 Próximo Paso

**Ejecuta la app ahora y copia todos los logs que veas en la consola desde que abres el perfil hasta que se estabiliza. Estos logs te mostrarán exactamente dónde está el problema.**


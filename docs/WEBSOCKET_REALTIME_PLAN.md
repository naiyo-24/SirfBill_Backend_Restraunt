# Real-Time WebSocket Architecture & Integration Plan

This document maps every place in the SirfBill Restaurant Backend where real-time WebSocket events should replace or supplement HTTP polling across **POS Counter**, **Kitchen Display (KDS)**, **Waiter Panel**, and **Customer QR Ordering**.

---

## 1. WebSocket Channels & Auth

### A. Staff & Terminal Channel (POS, KDS, Waiter, Admin)
- **Endpoint:** `WS /ws/restaurant/{outlet_id}?token=<JWT>`
- **Auth & Tenant Isolation:**
  - Validate `<JWT>` using `decode_token()` from `dependencies_tenant.py` and extract `tenant_id`.
  - Group connections in `ConnectionManager` by `(tenant_id, outlet_id)` so broadcasts are strictly isolated per tenant and outlet.
  - Keepalive: respond to `ping` with `pong`.

### B. Customer QR Order Channel (Public / No JWT)
- **Endpoint:** `WS /ws/customer/orders/{order_id}`
- **Scope:** Group connections by `order_id` so the customer's phone receives live status updates (`PENDING_CONFIRMATION` → `SENT_TO_KITCHEN` → `PREPARING` → `READY` → `SERVED` / `CANCELLED`) without polling `GET /api/restaurant/customer/orders/{order_id}`.

---

## 2. Codebase Touchpoints (Where to Broadcast)

### 1. `routes/restaurant_orders.py`
| Endpoint | Event Name | Target Channel(s) | Who Needs It |
|---|---|---|---|
| `POST /api/restaurant/customer/orders` | `qr_order.created` | `(tenant_id, outlet_id)` | POS Counter (`pending-qr`) |
| `POST /api/restaurant/customer/orders/{order_id}/cancel` | `qr_order.cancelled` | `(tenant_id, outlet_id)`, `order_id` | POS Counter, Customer |
| `POST /api/restaurant/orders/{order_id}/confirm-qr` | `qr_order.confirmed` | `(tenant_id, outlet_id)`, `order_id` | POS, KDS, Waiter, Customer |
| `POST /api/restaurant/orders/{order_id}/reject-qr` | `qr_order.rejected` | `(tenant_id, outlet_id)`, `order_id` | POS, Customer |
| `POST /api/restaurant/orders` | `order.created` | `(tenant_id, outlet_id)` | POS, Waiter |
| `PATCH /api/restaurant/orders/{order_id}` & `/{order_id}/items` | `order.updated` | `(tenant_id, outlet_id)`, `order_id` | POS, Waiter, Customer |
| `POST /api/restaurant/orders/{order_id}/send-to-kitchen` | `kds.ticket_created` | `(tenant_id, outlet_id)`, `order_id` | KDS, Waiter, Customer |
| `POST /api/restaurant/orders/{order_id}/transitions` | `order.status_changed` | `(tenant_id, outlet_id)`, `order_id` | POS, Waiter, KDS, Customer |
| `POST /api/restaurant/orders/{order_id}/items/{line_id}/void` | `order.item_voided` | `(tenant_id, outlet_id)` | POS, KDS, Waiter |
| `POST /api/restaurant/orders/{order_id}/settle` | `order.settled` | `(tenant_id, outlet_id)`, `order_id` | POS, Waiter, Tables, Customer |

### 2. `routes/restaurant_kitchen.py`
| Endpoint | Event Name | Target Channel(s) | Who Needs It |
|---|---|---|---|
| `POST /api/restaurant/kitchen/tickets/{ticket_id}/events` | `kds.ticket_updated` | `(tenant_id, outlet_id)`, `order_id` | KDS, Waiter (`READY` alert), POS, Customer |
| `PATCH /api/restaurant/kitchen/tickets/items/{ticket_item_id}/status` | `kds.item_updated` | `(tenant_id, outlet_id)`, `order_id` | KDS, Waiter, Customer |
| `POST /api/restaurant/kitchen/tickets/{ticket_id}/cancel` | `kds.ticket_cancelled` | `(tenant_id, outlet_id)`, `order_id` | KDS, POS, Waiter, Customer |

### 3. `routes/restaurant_tables.py`
| Endpoint | Event Name | Target Channel(s) | Who Needs It |
|---|---|---|---|
| `POST /api/restaurant/tables/{table_id}/open-order` | `table.updated` | `(tenant_id, outlet_id)` | Waiter, POS |
| `PATCH /PUT /api/restaurant/tables/{table_id}/status` | `table.updated` | `(tenant_id, outlet_id)` | Waiter, POS |
| `POST /PUT /PATCH /DELETE /api/restaurant/tables...` | `table.list_changed` | `(tenant_id, outlet_id)` | Waiter, POS |

### 4. `routes/restaurant_menu.py` (Optional / Nice-to-Have)
| Endpoint | Event Name | Target Channel(s) | Who Needs It |
|---|---|---|---|
| `PATCH /api/restaurant/menu/items/{item_id}/availability` | `menu.item_availability` | `(tenant_id, outlet_id)` | POS, Waiter, QR Menu |

---

## 3. Event Payload Format

Keep payloads lightweight — clients already have fetch methods, so sending the event type + IDs lets the UI refresh only the affected view:

```json
{
  "event": "kds.ticket_updated",
  "tenant_id": "4cb65632-0fa7-4050-bee6-43e3eb546b1e",
  "outlet_id": "03ed5320-1245-4830-bfb8-686d44d399b0",
  "order_id": "9f31f23e-13d5-49a0-ab4e-6fc6feac5598",
  "status": "READY",
  "timestamp": "2026-12-29T14:55:00Z"
}
```

---

## 4. Implementation Steps

1. **Create `utils/ws_manager.py`**: Thread-safe/async `ConnectionManager` with `connect_outlet`, `disconnect_outlet`, `broadcast_to_outlet`, `connect_order`, `broadcast_to_order`.
2. **Create `routes/restaurant_ws.py`**: Expose `/ws/restaurant/{outlet_id}` and `/ws/customer/orders/{order_id}` and mount in `main_tenant.py`.
3. **Wire broadcasts**: Call `await ws_manager.broadcast_to_outlet(...)` (or via `BackgroundTasks` / `anyio.from_thread.run` from sync routes) in the endpoints listed in Section 2.
4. **Update Flutter clients** (POS, KDS, Waiter, Customer QR): Connect on screen init, listen for events, and trigger targeted refreshes instead of 3–5s polling (keeping a 60s fallback sync).

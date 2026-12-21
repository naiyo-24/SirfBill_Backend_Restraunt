# Tenant Data Mapping

## 1. Active Tenants in Live Database (`sirfbill_restraunt`)
Currently, **1 active restaurant client** exists in the live database with **2 branches**:

| Tenant ID | Client Name | Branches (`restaurant_outlets`) | Target Tenant DB |
|---|---|---|---|
| `9f3670ca-438f-4251-984c-8fc230826a1b` | Karim's | 1. `00a2b6d2-2803-4384-817a-d8bbaa7a0f28` — Karim's - Original From Jama Masjid Delhi 6<br>2. `c59e73f6-fd38-4ca4-972f-50114ed001d8` — Karims Saltlake | `sirfbill_t001` |

## 2. Record Counts for Tenant `9f3670ca-438f-4251-984c-8fc230826a1b`
- **Users**: 16 (`1 ADMIN`, `4 MANAGER`, `3 CASHIER`, `4 WAITER`, `2 CHEF`, `1 KITCHEN`, `1 USER`)
- **Orders**: 172 (`restaurant_orders`), 407 (`restaurant_order_lines`), 166 (`restaurant_tenders`)
- **Kitchen Tickets**: 201 (`restaurant_kitchen_tickets`), 399 (`restaurant_kitchen_ticket_items`)
- **Menu**: 11 categories, 113 items
- **Customers**: 13 customers, 24 ledger entries
- **Inventory & Procurement**: 4 ingredients, 64 stock ledger entries, 13 POs, 12 GRNs
- **Audit Events**: 813 rows

## 3. Global Catalogs (Shared Across All Tenants)
- `subscription_plans` (4 rows)
- `service_plans` (8 rows)
- `hardware_products` (7 rows)

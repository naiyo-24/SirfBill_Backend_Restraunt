# Database Schema Audit

## 1. Summary
- **Total Tables in Live DB**: 42 (41 application tables + `alembic_version`).
- **Consolidated Baseline**: `alembic/versions/b2d4f6h8j0l2_final_consolidated_schema.py` (includes `tenants` table definition for `sirfbill_master`).

## 2. Table Classification

### A. Global / Platform Catalog Tables (No `tenant_id`)
These belong in `sirfbill_master` (or synced as read-only catalogs):
- `subscription_plans` (4 rows)
- `service_plans` (8 rows)
- `hardware_products` (7 rows)
- `alembic_version` (1 row)

### B. Tenant-Scoped Root & Branch Tables (`tenant_id` present)
- `restaurant_outlets` (2 rows, `tenant_id`)
- `shops` (2 rows, `tenant_id`)
- `users` (16 rows, `tenant_id`, `outlet_id`)
- `distributors` (2 rows, `tenant_id`)
- `tenant_subscriptions` (2 rows, `tenant_id`, `outlet_id`)
- `subscription_payments` (2 rows, `tenant_id`)
- `hardware_orders` (11 rows, `tenant_id`, `outlet_id`)

### C. Operational Restaurant Tables (`tenant_id` and/or `outlet_id`)
- `restaurant_tables` (6 rows)
- `restaurant_menu_categories` (11 rows), `restaurant_menu_items` (113 rows), `restaurant_modifier_groups` (0 rows)
- `restaurant_orders` (172 rows), `restaurant_tenders` (166 rows)
- `restaurant_customers` (13 rows), `restaurant_customer_ledger` (24 rows), `restaurant_loyalty_rules` (1 row), `restaurant_crm_notifications` (25 rows)
- `restaurant_ingredient_categories` (2 rows), `restaurant_ingredients` (4 rows), `restaurant_stock_ledger` (64 rows)
- `restaurant_suppliers` (2 rows), `restaurant_purchase_orders` (13 rows), `restaurant_grn` (12 rows)
- `restaurant_stock_audits` (2 rows), `restaurant_stock_transfers` (6 rows)
- `restaurant_audit_events` (813 rows), `restaurant_shifts` (0 rows)

### D. Child Tables (Scoped via Parent FK, no `tenant_id`)
- `restaurant_order_lines` (407 rows → `order_id`)
- `restaurant_kitchen_tickets` (201 rows → `order_id`), `restaurant_kitchen_ticket_items` (399 rows → `ticket_id`), `restaurant_kitchen_events` (201 rows → `ticket_id`)
- `restaurant_purchase_order_items` (13 rows → `po_id`), `restaurant_grn_items` (12 rows → `grn_id`)
- `restaurant_stock_audit_items` (2 rows → `audit_id`), `restaurant_stock_transfer_items` (6 rows → `transfer_id`)
- `restaurant_refunds` (0 rows → `tender_id`, `order_id`)
- `restaurant_recipes` (2 rows → `outlet_id`, `item_id`)
- `shop_settings` (2 rows → `shop_id`)

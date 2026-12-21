# Current Architecture Audit

## 1. High-Level Overview
- **Framework**: FastAPI (`main.py`, 202+ OpenAPI paths across 16+ mounted routers).
- **Database**: Single PostgreSQL database (`sirfbill_restraunt`) configured via `DB_USER`, `DB_PASSWORD`, `DB_HOST`, `DB_PORT`, `DB_NAME` in `.env`.
- **ORM & Migrations**: SQLAlchemy 2.x (`Base.metadata.create_all(bind=engine)` on startup in `main.py`) + Alembic (`alembic/versions/b2d4f6h8j0l2_final_consolidated_schema.py` at `head`).
- **Engine & Pooling (`models/database.py`)**:
  - Already has a thread-safe `_engine_cache` (`_get_engine(db_name, pool_size=10, max_overflow=20)` with `pool_pre_ping=True`, `pool_recycle=300`) and `MASTER_DB_NAME = "sirfbill_master"`.
  - Legacy `SessionLocal` and `get_db()` are still used by all routes (`Depends(get_db)`).

## 2. Authentication, JWT & Permissions (`routes/auth.py`, `dependencies.py`)
- **JWT Token**: Issued by `create_access_token` with `sub` (user UUID), `tenant_id`, and `role`.
- **Dependencies**:
  - `get_current_user` / `get_optional_current_user`: Extracts user from `Authorization: Bearer ...` (and fallback headers `x-access-token`, `x-token`, `token`).
  - `get_user_scoped_outlet_id(db, current_user, outlet_id)`: Resolves outlet scope within the user's `tenant_id`.
  - `check_active_subscription(tenant_id, db, outlet_id)`: Validates active branch subscription; blocks expired branches with `402 Payment Required` on login and QR ordering.

## 3. Core Domain Modules
- **POS & Orders**: `routes/restaurant_orders.py`, `routes/restaurant_tenders.py`, `routes/restaurant_tables.py` (includes Customer QR Dine-In ordering).
- **Kitchen / KDS**: `routes/restaurant_kitchen.py` (synchronous KOT generation via `send_to_kitchen()` + station routing).
- **Inventory & Procurement**: `routes/restaurant_inventory.py`, `routes/restaurant_procurement.py`, `routes/restaurant_stock_transfer.py`.
- **Subscriptions & Services**: `routes/restaurant_subscriptions.py` (Razorpay + GST invoices), `routes/service_plans.py`, `routes/hardware_products.py`.
- **File Storage**: Local filesystem under `uploads/` (`bills/`, `kots/`, `invoices/`, `brand/`, `signatures/`, `inventory/`, `procurement/`, `shop/`, `cache/`).

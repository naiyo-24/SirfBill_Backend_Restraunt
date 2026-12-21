# Migration Risk Report

| Risk | Severity | Mitigation |
|---|---|---|
| **Public QR Dine-In Routes (`/api/restaurant/customer/*`)** have no JWT | **High** | Customer QR URLs only contain `outlet_id` / `table_id`. Must resolve `tenant_id` via `sirfbill_master` (e.g. `tenant_outlets` lookup or subdomain) before opening the tenant DB session. |
| **Login (`POST /api/auth/admin-login`)** before tenant DB is known | **High** | `sirfbill_master` must map user email/phone or subdomain to `tenant_id` → `db_name` so login queries the right tenant DB. |
| **PostgreSQL Connection Exhaustion** across N tenants | **Medium** | Lower per-tenant `pool_size` (e.g. `5`, `max_overflow=5`) and dispose idle engines when `len(_engine_cache)` exceeds threshold. |
| **Global Catalog Joins** (`subscription_plans`, `service_plans`, `hardware_products`) | **Medium** | Keep global catalogs in `sirfbill_master` and query them via `master_db` session, or sync read-only copies. |
| **Local File Uploads (`uploads/`)** | **Low** | Namespace uploaded files by `uploads/{tenant_id}/...` or keep existing paths intact during migration. |

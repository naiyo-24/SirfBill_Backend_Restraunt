# Migration Strategy (Database-per-Client)

## 1. Target Topology
- **Master DB (`sirfbill_master`)**: Holds `tenants`, `tenant_databases`, `subscription_plans`, `service_plans`, `hardware_products`, `tenant_subscriptions`, `subscription_payments`, `tenant_migrations`, `provisioning_logs`, `platform_admins`.
- **Tenant DBs (`sirfbill_t001`, `sirfbill_t002`, ...)**: One PostgreSQL database per independent restaurant client. All branches (`restaurant_outlets`) of that client live inside the same tenant DB.

## 2. Staged Execution
1. **Phase 1 (Backup)**: Take full `pg_dump` of `sirfbill_restraunt` and test restore on staging.
2. **Phase 2 (Master DB)**: Create `sirfbill_master`, run `tenants` + catalog migrations, seed global catalogs (`subscription_plans`, `service_plans`, `hardware_products`).
3. **Phase 3 (Dynamic DB Resolver)**: Wire `get_tenant_db(request)` using `_engine_cache` in `models/database.py` (with bounded pool sizes, e.g. `pool_size=5, max_overflow=10`). Resolve tenant from **authenticated JWT / subdomain**, never from client-supplied DB names.
4. **Phase 4 & 5 (Provisioning & Branches)**: Super Admin registration creates `sirfbill_tXXX`, runs `alembic upgrade head`, seeds defaults, and marks tenant active. Adding a branch inserts into `restaurant_outlets` inside the existing tenant DB.
5. **Phase 6 (Data Migration)**: Create `sirfbill_t001`, run `alembic upgrade head`, copy all rows for `9f3670ca-438f-4251-984c-8fc230826a1b` preserving UUIDs, timestamps, invoice numbers, and FK order, and validate row counts + financial totals.
6. **Phase 7–10 (Cutover)**: Update routes to use `get_tenant_db`, test isolation, freeze writes on old DB briefly, sync delta, and switch routing.

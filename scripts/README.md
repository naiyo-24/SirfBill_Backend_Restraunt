# SirfBill Database Scripts

This directory contains database initialization and management scripts.

## Master Database Setup (Multi-Tenant Mode)

### 1. Initialize Master Database

Run this **once** to create the master registry database `sirfbill_master` and all its tables:

```bash
python scripts/init_master_db.py
```

Or using Make:

```bash
make init-master-db
```

This creates:
- Database: `sirfbill_master` (configurable via `MASTER_DB_NAME` env var)
- Table: `tenants` - Registry of all tenant databases

### 2. Initialize Default Tenant Database

If you're starting fresh in multi-tenant mode, initialize the default tenant database:

```bash
python -c "from models.database import init_default_db; init_default_db()"
```

Or create a specific tenant:

```bash
make create-tenant NAME="My Restaurant" USER="admin"
```

## Running Migrations

### Master Database Migrations

```bash
# View current migration state
alembic -c alembic/tenants.ini current

# Apply migrations
alembic -c alembic/tenants.ini upgrade head

# Create new migration
alembic -c alembic/tenants.ini revision -m "add new feature"
```

### Tenant Database Migrations

For tenant databases, use the main Alembic configuration:

```bash
alembic upgrade head
```

## Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `DB_USER` | PostgreSQL username | `postgres` |
| `DB_PASSWORD` | PostgreSQL password | `postgres` |
| `DB_HOST` | PostgreSQL host | `localhost` |
| `DB_PORT` | PostgreSQL port | `5432` |
| `DB_NAME` | Default tenant database name | `sirfbill_restraunt` |
| `MASTER_DB_NAME` | Master registry database | `sirfbill_master` |

## Multi-Tenant Workflow

1. **First-time setup:**
   ```bash
   # Create master database with tenant registry
   python scripts/init_master_db.py

   # Verify master DB is accessible
   python -c "from models.master_database import MasterSessionLocal; from models.master_models import Tenant; db = MasterSessionLocal(); print('Tenants:', db.query(Tenant).count()); db.close()"
   ```

2. **Create a new tenant:**
   ```python
   from models.tenant_manager import TenantManager
   
   tenant_mgr = TenantManager()
   tenant = tenant_mgr.create_tenant(
       name="My Restaurant",
       owner_user="admin@sirfbill.com",
       subdomain="myrestaurant"
   )
   ```

3. **Provision the tenant database:**
   - Database is automatically created with `create_tenant=True`
   - Tables are automatically initialized

4. **Verify tenant is ready:**
   ```python
   from models.tenant_manager import TenantManager
   
   tenant_mgr = TenantManager()
   tenant = tenant_mgr.get_tenant_by_subdomain("myrestaurant")
   print(f"Tenant {tenant.name} -> {tenant.db_name}")
   ```

## Troubleshooting

### "database does not exist"

Make sure:
1. Master database has been initialized
2. PostgreSQL is running (`brew services start postgresql@15` on Mac)
3. Environment variables are set in `.env` file

### "tenant not found"

When making requests:
1. Ensure JWT token includes `tenant_id` in the payload
2. Check the master database contains the tenant record
3. Verify tenant's `is_active` is `True`

### Connection Issues

```bash
# Test PostgreSQL connection
psql -h localhost -U postgres -d sirfbill_master

# Check if databases exist
psql -h localhost -U postgres -c "\l"
```
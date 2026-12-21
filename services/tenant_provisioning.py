import os
import re
import uuid
from datetime import timedelta
import sqlalchemy as sa
from sqlalchemy.orm import sessionmaker
from dotenv import load_dotenv

from models import Base
from models.user import User
from models.shop import Shop
from models.restaurant_outlet import RestaurantOutlet
from models.restaurant_subscription import SubscriptionPlan, TenantSubscription
from utils.timezone import get_current_time

load_dotenv()


def slugify_db_name(restaurant_name: str) -> str:
    slug = re.sub(r"[^a-z0-9]+", "_", restaurant_name.lower()).strip("_")
    if not slug:
        slug = uuid.uuid4().hex[:8]
    return f"sirfbill_{slug}"[:63]


def _get_pg_params():
    return (
        os.getenv("DB_HOST", "localhost"),
        os.getenv("DB_PORT", "5432"),
        os.getenv("DB_USER", "postgres"),
        os.getenv("DB_PASSWORD", "postgres"),
        os.getenv("MASTER_DB_NAME", "sirfbill_master"),
    )


def provision_new_tenant(
    restaurant_name: str,
    admin_name: str,
    admin_phone: str,
    admin_email: str,
    hashed_password: str,
    subdomain: str | None = None,
) -> dict:
    """
    Automatically provisions a dedicated PostgreSQL database for a new restaurant client,
    initializes all schema tables, seeds default outlet/shop/admin/subscription,
    and registers the tenant in sirfbill_master.
    """
    host, port, user, pwd, master_db = _get_pg_params()
    tenant_id = uuid.uuid4()
    db_name = slugify_db_name(restaurant_name)
    sub = subdomain or re.sub(r"[^a-z0-9]+", "-", restaurant_name.lower()).strip("-") or str(tenant_id)[:8]

    master_engine = sa.create_engine(f"postgresql+psycopg2://{user}:{pwd}@{host}:{port}/{master_db}")
    admin_engine = sa.create_engine(
        f"postgresql+psycopg2://{user}:{pwd}@{host}:{port}/postgres",
        isolation_level="AUTOCOMMIT",
    )

    try:
        # 1. Create physical PostgreSQL database if not exists
        with admin_engine.connect() as conn:
            exists = conn.execute(sa.text("SELECT 1 FROM pg_database WHERE datname = :d"), {"d": db_name}).scalar()
            if not exists:
                conn.execute(sa.text(f'CREATE DATABASE "{db_name}";'))

        # 2. Initialize schema in the new tenant database
        tenant_engine = sa.create_engine(f"postgresql+psycopg2://{user}:{pwd}@{host}:{port}/{db_name}")
        with tenant_engine.begin() as conn:
            conn.execute(sa.text("CREATE EXTENSION IF NOT EXISTS pg_trgm;"))
        Base.metadata.create_all(bind=tenant_engine)

        # 3. Seed primary outlet, shop, admin user, and complimentary subscription
        TenantSession = sessionmaker(bind=tenant_engine)
        tdb = TenantSession()
        try:
            now = get_current_time()
            outlet = RestaurantOutlet(
                tenant_id=tenant_id,
                name=restaurant_name,
                code="MAIN",
                is_active=True,
            )
            tdb.add(outlet)
            tdb.flush()

            shop = Shop(
                tenant_id=tenant_id,
                name=restaurant_name,
                code=f"SHP-{str(tenant_id)[:6].upper()}",
                address="Main Branch",
                contact_number=admin_phone,
                status="ACTIVE",
                is_primary=True,
            )
            tdb.add(shop)

            admin_user = User(
                tenant_id=tenant_id,
                outlet_id=outlet.id,
                role="ADMIN",
                phone=admin_phone,
                name=admin_name,
                email=admin_email,
                password=hashed_password,
                is_active=True,
            )
            tdb.add(admin_user)

            default_plan = tdb.query(SubscriptionPlan).filter(SubscriptionPlan.plan_code == "RESTAURANT_PRO_299").first()
            if not default_plan:
                default_plan = SubscriptionPlan(
                    plan_code="RESTAURANT_PRO_299",
                    name="SirfBill Restaurant Pro (1 Month)",
                    price=299.00,
                    currency="INR",
                    billing_cycle="1 Month",
                    duration_days=30,
                    features=[],
                    is_active=True,
                )
                tdb.add(default_plan)
                tdb.flush()

            tdb.add(TenantSubscription(
                tenant_id=tenant_id,
                outlet_id=outlet.id,
                plan_id=default_plan.id,
                status="ACTIVE",
                price_paid=0.00,
                currency="INR",
                started_at=now,
                expires_at=now + timedelta(days=365),
                payment_method="FREE_TRIAL",
                payment_reference="AUTO_PROVISIONED",
            ))
            tdb.commit()
        finally:
            tdb.close()
            tenant_engine.dispose()

        # 4. Register in sirfbill_master
        with master_engine.begin() as mconn:
            mconn.execute(sa.text("""
                INSERT INTO tenants (id, name, subdomain, db_name, is_active, schema_version)
                VALUES (:id, :name, :sub, :db, TRUE, 'b2d4f6h8j0l2')
            """), {"id": str(tenant_id), "name": restaurant_name, "sub": sub, "db": db_name})
            mconn.execute(sa.text("""
                INSERT INTO provisioning_logs (tenant_id, action, status, details)
                VALUES (:tid, 'PROVISION_DB', 'SUCCESS', :details)
            """), {"tid": str(tenant_id), "details": f"Created DB {db_name}"})

        return {"tenant_id": str(tenant_id), "db_name": db_name, "subdomain": sub, "status": "ACTIVE"}
    except Exception as e:
        with master_engine.begin() as mconn:
            mconn.execute(sa.text("""
                INSERT INTO provisioning_logs (tenant_id, action, status, details)
                VALUES (:tid, 'PROVISION_DB', 'FAILED', :details)
            """), {"tid": str(tenant_id), "details": str(e)})
        raise
    finally:
        master_engine.dispose()
        admin_engine.dispose()

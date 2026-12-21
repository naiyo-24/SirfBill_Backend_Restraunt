#!/usr/bin/env python3
"""
Tenant Manager - Multi-Tenant Database Provisioning

Handles creation of tenant-specific databases based on the master registry.
"""
import os
import uuid
import logging
from typing import Optional, Dict, Any
from contextlib import contextmanager

from sqlalchemy import create_engine, text
from sqlalchemy.orm import sessionmaker
from dotenv import load_dotenv

# Lazy import to avoid circular dependencies
_load_env_called = False


def _ensure_env_loaded():
    """Ensure environment variables are loaded."""
    global _load_env_called
    if not _load_env_called:
        load_dotenv()
        _load_env_called = True


logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)


class TenantManager:
    """
    Manages tenant database creation and provisioning.

    Usage:
        tenant_mgr = TenantManager()

        # Create a new tenant
        tenant = tenant_mgr.create_tenant(
            name="My Restaurant",
            owner_user="admin@sirfbill.com",
            subdomain="myrestaurant"
        )

        # Get database URL for tenant
        db_url = tenant_mgr.get_tenant_db_url(tenant.db_name)
    """

    def __init__(self):
        _ensure_env_loaded()
        self.master_db_url = self._build_master_db_url()
        self._master_engine = None

    def _build_master_db_url(self) -> str:
        """Build the master database connection URL."""
        user = os.getenv("DB_USER", "postgres")
        password = os.getenv("DB_PASSWORD", "postgres")
        host = os.getenv("DB_HOST", "localhost")
        port = os.getenv("DB_PORT", "5432")
        master_db = os.getenv("MASTER_DB_NAME", "sirfbill_master")

        return f"postgresql+psycopg2://{user}:{password}@{host}:{port}/{master_db}"

    @property
    def master_engine(self):
        """Lazily create and cache the master database engine."""
        if self._master_engine is None:
            self._master_engine = create_engine(
                self.master_db_url,
                pool_size=5,
                max_overflow=10,
                pool_pre_ping=True
            )
        return self._master_engine

    def create_tenant(
        self,
        name: str,
        owner_user: str,
        subdomain: Optional[str] = None,
        db_name: Optional[str] = None,
        config: Optional[Dict[str, Any]] = None,
        create_db: bool = True
    ) -> Any:
        """
        Create a new tenant with their own database.

        Args:
            name: Human-readable tenant name
            owner_user: Email or identifier of the tenant owner
            subdomain: Optional subdomain for tenant (auto-generated if not provided)
            db_name: Optional database name (auto-generated if not provided)
            config: Optional tenant-specific configuration
            create_db: Whether to actually create the database

        Returns:
            Tenant model instance from master database
        """
        # Lazy import to avoid circular imports
        from models.master_database import MasterSessionLocal
        from models.master_models import Tenant

        # Generate db_name and subdomain if not provided
        if db_name is None:
            db_name = f"sirfbill_tenant_{uuid.uuid4().hex[:8]}"

        if subdomain is None:
            subdomain = name.lower().replace(" ", "-").replace("_", "-")[:32]

        # Check if tenant already exists
        db = MasterSessionLocal()
        try:
            existing = db.query(Tenant).filter(
                Tenant.db_name == db_name
            ).first()

            if existing:
                logger.warning(f"Tenant database '{db_name}' already exists")
                return existing

            # Create tenant record
            tenant = Tenant(
                id=uuid.uuid4(),
                name=name,
                subdomain=subdomain,
                db_name=db_name,
                db_host=os.getenv("DB_HOST", "localhost"),
                db_port=int(os.getenv("DB_PORT", "5432")),
                is_active=True,
                config=config or {},
                schema_version="1.0.0"
            )

            db.add(tenant)
            db.commit()
            db.refresh(tenant)

            logger.info(f"Created tenant registry entry: {tenant.id}")

            # Create the actual database if requested
            if create_db:
                self._create_tenant_database(tenant.db_name)
                self._initialize_tenant_schema(tenant.db_name)

            return tenant

        finally:
            db.close()

    def _create_tenant_database(self, db_name: str) -> bool:
        """Create a new PostgreSQL database for a tenant."""
        # Connect to postgres database to create new database
        admin_url = self._build_admin_db_url()
        admin_engine = create_engine(admin_url, isolation_level="AUTOCOMMIT")

        try:
            with admin_engine.connect() as conn:
                # Check if database exists
                result = conn.execute(
                    text("SELECT 1 FROM pg_database WHERE datname = :db_name"),
                    {"db_name": db_name}
                )

                if result.fetchone():
                    logger.info(f"Database '{db_name}' already exists")
                    return True

                # Create database
                conn.execute(text(f"CREATE DATABASE {db_name}"))
                logger.info(f"Created database '{db_name}'")
                return True

        except Exception as e:
            logger.error(f"Failed to create database '{db_name}': {e}")
            return False
        finally:
            admin_engine.dispose()

    def _build_admin_db_url(self) -> str:
        """Build URL for admin connection (to postgres DB for creating databases)."""
        user = os.getenv("DB_USER", "postgres")
        password = os.getenv("DB_PASSWORD", "postgres")
        host = os.getenv("DB_HOST", "localhost")
        port = os.getenv("DB_PORT", "5432")

        return f"postgresql+psycopg2://{user}:{password}@{host}:{port}/postgres"

    def _initialize_tenant_schema(self, db_name: str) -> bool:
        """Initialize the tenant database schema."""
        tenant_url = self.get_tenant_db_url(db_name)
        engine = create_engine(tenant_url)

        try:
            # Import here to avoid circular imports at module load time
            from models.database import init_tenant_tables
            init_tenant_tables(engine)
            logger.info(f"Initialized schema for tenant database '{db_name}'")
            return True
        except Exception as e:
            logger.error(f"Failed to initialize tenant schema '{db_name}': {e}")
            return False
        finally:
            engine.dispose()

    def get_tenant_db_url(self, db_name: str) -> str:
        """Build the database URL for a specific tenant."""
        user = os.getenv("DB_USER", "postgres")
        password = os.getenv("DB_PASSWORD", "postgres")
        host = os.getenv("DB_HOST", "localhost")
        port = os.getenv("DB_PORT", "5432")

        return f"postgresql+psycopg2://{user}:{password}@{host}:{port}/{db_name}"

    def get_tenant_by_id(self, tenant_id: str) -> Optional[Any]:
        """Get tenant record by ID."""
        from models.master_database import MasterSessionLocal
        from models.master_models import Tenant

        db = MasterSessionLocal()
        try:
            return db.query(Tenant).filter(
                Tenant.id == tenant_id,
                Tenant.is_active == True
            ).first()
        finally:
            db.close()

    def get_tenant_by_subdomain(self, subdomain: str) -> Optional[Any]:
        """Get tenant record by subdomain."""
        from models.master_database import MasterSessionLocal
        from models.master_models import Tenant

        db = MasterSessionLocal()
        try:
            return db.query(Tenant).filter(
                Tenant.subdomain == subdomain,
                Tenant.is_active == True
            ).first()
        finally:
            db.close()

    def delete_tenant(self, tenant_id: str) -> bool:
        """
        Delete a tenant (soft delete) and optionally drop their database.

        Args:
            tenant_id: UUID of the tenant to delete

        Returns:
            True if successful, False otherwise
        """
        from models.master_database import MasterSessionLocal
        from models.master_models import Tenant

        db = MasterSessionLocal()
        try:
            tenant = db.query(Tenant).filter(Tenant.id == tenant_id).first()
            if not tenant:
                return False

            # Soft delete
            tenant.is_active = False
            db.commit()

            # Optionally drop database (disabled by default)
            # self._drop_tenant_database(tenant.db_name)

            logger.info(f"Soft-deleted tenant '{tenant.name}'")
            return True

        finally:
            db.close()

    def cleanup_all(self) -> int:
        """
        Drop all tenant databases (development only!).

        WARNING: This will delete ALL tenant databases!
        """
        from models.master_database import MasterSessionLocal
        from models.master_models import Tenant

        db = MasterSessionLocal()
        try:
            tenants = db.query(Tenant).all()
            count = 0

            for tenant in tenants:
                if self._drop_tenant_database(tenant.db_name):
                    count += 1

            db.query(Tenant).update({Tenant.is_active: False})
            db.commit()

            logger.warning(f"Disabled {len(tenants)} tenants")
            return count

        finally:
            db.close()

    def _drop_tenant_database(self, db_name: str) -> bool:
        """Drop a tenant database."""
        admin_url = self._build_admin_db_url()
        admin_engine = create_engine(admin_url, isolation_level="AUTOCOMMIT")

        try:
            with admin_engine.connect() as conn:
                # Terminate all connections to the database
                conn.execute(text(f"""
                    SELECT pg_terminate_backend(pid)
                    FROM pg_stat_activity
                    WHERE datname = '{db_name}' AND pid <> pg_backend_pid()
                """))

                # Drop database
                conn.execute(text(f"DROP DATABASE IF EXISTS {db_name}"))
                logger.info(f"Dropped database '{db_name}'")
                return True

        except Exception as e:
            logger.error(f"Failed to drop database '{db_name}': {e}")
            return False
        finally:
            admin_engine.dispose()


# Convenience function for quick tenant lookup
def get_active_tenants() -> list:
    """Get list of all active tenants."""
    from models.master_database import MasterSessionLocal
    from models.master_models import Tenant

    db = MasterSessionLocal()
    try:
        return db.query(Tenant).filter(Tenant.is_active == True).all()
    finally:
        db.close()
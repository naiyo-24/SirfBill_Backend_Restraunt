"""
SQLAlchemy Database Configuration

This module provides database connectivity for the SirfBill Restaurant Backend.
It supports both single-tenant (legacy) and multi-tenant (dynamic) modes.

For Multi-Tenant Mode:
    - Import and use: from dependencies_tenant import tenant_db_manager, get_tenant_db
    - Use: db = next(get_tenant_db(request))

For Single-Tenant Mode:
    - Use: db = next(get_db())
"""
import os
import threading
from typing import Optional, Generator, Any
from sqlalchemy import create_engine, text
from sqlalchemy.orm import sessionmaker, declarative_base
from dotenv import load_dotenv

load_dotenv()

# ============================================================================
# DATABASE CONFIGURATION
# ============================================================================
DB_USER = os.getenv("DB_USER", "postgres")
DB_PASSWORD = os.getenv("DB_PASSWORD", "postgres")
DB_HOST = os.getenv("DB_HOST", "db")
DB_PORT = os.getenv("DB_PORT", "5432")
DB_NAME = os.getenv("DB_NAME", "sirfbill_restraunt")
MASTER_DB_NAME = os.getenv("MASTER_DB_NAME", "sirfbill_master")

# ============================================================================
# ENGINE CACHE (Thread-safe)
# ============================================================================
_engine_cache: dict = {}
_cache_lock = threading.Lock()

def _get_engine(db_name: str, pool_size: int = 10, max_overflow: int = 20) -> Any:
    """Get or create an SQLAlchemy engine with caching."""
    cache_key = f"{db_name}"

    with _cache_lock:
        if cache_key not in _engine_cache:
            url = f"postgresql+psycopg2://{DB_USER}:{DB_PASSWORD}@{DB_HOST}:{DB_PORT}/{db_name}"
            _engine_cache[cache_key] = create_engine(
                url,
                pool_pre_ping=True,
                pool_recycle=300,
                pool_size=pool_size,
                max_overflow=max_overflow
            )
        return _engine_cache[cache_key]

# ============================================================================
# BASE CLASS
# ============================================================================
Base = declarative_base()

# Legacy SessionLocal for backward compatibility with existing code
# This creates a default session factory bound to the default database
_session_local = sessionmaker(autocommit=False, autoflush=False, bind=None)
engine = _get_engine(DB_NAME)
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

# Export for Alembic migrations
SQLALCHEMY_DATABASE_URL = f"postgresql+psycopg2://{DB_USER}:{DB_PASSWORD}@{DB_HOST}:{DB_PORT}/{DB_NAME}"


# ============================================================================
# DATABASE SESSIONS
# ============================================================================

def get_db_for_db_name(db_name: str) -> Generator:
    """Get a database session for a specific database name."""
    engine = _get_engine(db_name)
    session_factory = sessionmaker(autocommit=False, autoflush=False, bind=engine)
    db = session_factory()
    try:
        yield db
    finally:
        db.close()


def get_default_db() -> Generator:
    """Get database session for the default database (backward compatibility)."""
    yield from get_db_for_db_name(DB_NAME)


# Keep this for backward compatibility with existing code
def get_db() -> Generator:
    """
    Tenant-aware database dependency.
    Uses the active tenant's database from tenant context if set (e.g. by
    tenant_routing_middleware in main_tenant.py), otherwise falls back to DB_NAME.
    """
    from dependencies_tenant import get_tenant_context
    ctx = get_tenant_context()
    db_name = ctx.get("db_name") or DB_NAME
    yield from get_db_for_db_name(db_name)


# ============================================================================
# TENANT DATABASE MANAGEMENT
# ============================================================================

def create_tenant_database(db_name: str) -> bool:
    """
    Create a new PostgreSQL database for a tenant.
    Returns True on success, False on failure.
    """
    admin_url = f"postgresql+psycopg2://{DB_USER}:{DB_PASSWORD}@{DB_HOST}:{DB_PORT}/postgres"
    admin_engine = create_engine(admin_url, isolation_level="AUTOCOMMIT")

    try:
        with admin_engine.connect() as conn:
            # Check if database exists
            result = conn.execute(text("SELECT 1 FROM pg_database WHERE datname = :db_name"), {"db_name": db_name})
            if not result.fetchone():
                conn.execute(text(f"CREATE DATABASE {db_name}"))
            conn.close()
        return True
    except Exception as e:
        print(f"Error creating tenant database {db_name}: {e}")
        return False
    finally:
        admin_engine.dispose()


def create_tenant_tables(db_name: str) -> bool:
    """
    Create tables in a tenant's database using Alembic migrations.
    This ensures the schema is fully migrated, including columns added
    via migrations (like gst_applicable and discount_pct).
    Returns True on success.
    """
    try:
        from alembic import command
        from alembic.config import Config

        engine = _get_engine(db_name)

        # Create a temporary Alembic config for this tenant database
        tenant_alembic_cfg = Config()
        tenant_alembic_cfg.set_main_option("script_location", "alembic")
        tenant_alembic_cfg.set_main_option("sqlalchemy.url", str(engine.url))

        # Run migrations to ensure schema is up-to-date
        command.upgrade(tenant_alembic_cfg, "head")

        engine.dispose()
        return True
    except Exception as e:
        print(f"Error creating tenant tables in {db_name}: {e}")
        return False


def create_tenant_database_and_tables(db_name: str) -> bool:
    """Create both database and tables for a new tenant."""
    if not create_tenant_database(db_name):
        return False
    return create_tenant_tables(db_name)


def init_tenant_tables(engine) -> bool:
    """
    Initialize tables in a tenant's database using Alembic migrations.

    This ensures the schema is fully migrated, including columns added
    via migrations (like gst_applicable and discount_pct).

    Args:
        engine: SQLAlchemy engine for the tenant database

    Returns:
        True on success
    """
    try:
        from alembic import command
        from alembic.config import Config

        # Run migrations to ensure schema is up-to-date
        tenant_alembic_cfg = Config()
        tenant_alembic_cfg.set_main_option("script_location", "alembic")
        tenant_alembic_cfg.set_main_option("sqlalchemy.url", str(engine.url))

        command.upgrade(tenant_alembic_cfg, "head")
        return True
    except Exception as e:
        print(f"Error initializing tenant tables: {e}")
        return False


def init_default_db():
    """
    Initialize the default tenant database.
    Creates database and tables if they don't exist.
    """
    print(f"Initializing default database: {DB_NAME}")
    if create_tenant_database_and_tables(DB_NAME):
        print(f"✓ Default database '{DB_NAME}' is ready")


# ============================================================================
# DATABASE DISPOSAL
# ============================================================================

def clear_engine_cache():
    """Clear all cached engines (useful during testing or tenant cleanup)."""
    with _cache_lock:
        for engine in _engine_cache.values():
            engine.dispose()
        _engine_cache.clear()


# ============================================================================
# MASTER DATABASE HELPERS
# ============================================================================

def get_master_db_engine():
    """Get/create the engine for the Master database."""
    return _get_engine(MASTER_DB_NAME)


def get_master_db_session() -> Generator:
    """Get a session for the Master database."""
    engine = get_master_db_engine()
    session_factory = sessionmaker(autocommit=False, autoflush=False, bind=engine)
    db = session_factory()
    try:
        yield db
    finally:
        db.close()
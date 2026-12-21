#!/usr/bin/env python3
"""
Master Database Initialization Script

Run this script ONCE to create the master database and tenant registry.
This should be run before enabling multi-tenant mode.

Usage:
    python scripts/init_master_db.py

Environment Variables:
    DB_HOST, DB_PORT, DB_USER, DB_PASSWORD - Connection to PostgreSQL server
    MASTER_DB_NAME - Name of the master database to create (default: sirfbill_master)
"""
import os
import sys
from sqlalchemy import create_engine, text
from sqlalchemy.orm import sessionmaker
from dotenv import load_dotenv

# Add parent directory to path for imports
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

load_dotenv()

DB_USER = os.getenv("DB_USER", "postgres")
DB_PASSWORD = os.getenv("DB_PASSWORD", "postgres")
DB_HOST = os.getenv("DB_HOST", "localhost")
DB_PORT = os.getenv("DB_PORT", "5432")
MASTER_DB_NAME = os.getenv("MASTER_DB_NAME", "sirfbill_master")


def create_master_database():
    """Create the master database if it doesn't exist."""
    # Connect to default 'postgres' DB to create new database
    admin_url = f"postgresql+psycopg2://{DB_USER}:{DB_PASSWORD}@{DB_HOST}:{DB_PORT}/postgres"
    admin_engine = create_engine(admin_url, isolation_level="AUTOCOMMIT")

    try:
        with admin_engine.connect() as conn:
            # Check if database exists
            result = conn.execute(text("SELECT 1 FROM pg_database WHERE datname = :db_name"), {"db_name": MASTER_DB_NAME})
            if result.fetchone():
                print(f"✓ Database '{MASTER_DB_NAME}' already exists")
                return True

            # Create database
            conn.execute(text(f"CREATE DATABASE {MASTER_DB_NAME}"))
            print(f"✓ Created database '{MASTER_DB_NAME}'")
    except Exception as e:
        print(f"✗ Error creating database: {e}")
        return False
    finally:
        admin_engine.dispose()

    return True


def create_master_tables():
    """Create tables in the master database."""
    from models.master_database import MasterBase, master_engine
    from models.master_models import Tenant

    # Create all tables defined in master_models
    MasterBase.metadata.create_all(bind=master_engine)
    print("✓ Created master tables (tenants registry)")

    # Add pg_trgm extension if available (for fast subdomain lookups)
    try:
        with master_engine.connect() as conn:
            conn.execute(text("CREATE EXTENSION IF NOT EXISTS pg_trgm;"))
            conn.execute(text("CREATE INDEX IF NOT EXISTS idx_tenants_subdomain_trgm ON tenants USING gin (subdomain gin_trgm_ops);"))
            conn.execute(text("CREATE INDEX IF NOT EXISTS idx_tenants_dbname ON tenants (db_name);"))
            conn.commit()
        print("✓ Created indexes on master tables")
    except Exception as e:
        print(f"⚠ Note: Could not create extensions/indexes: {e}")


def verify_master_db():
    """Verify the master database is accessible and has tables."""
    from models.master_database import MasterSessionLocal
    from models.master_models import Tenant

    db = MasterSessionLocal()
    try:
        count = db.query(Tenant).count()
        print(f"✓ Master database connected. Existing tenants: {count}")
        return True
    except Exception as e:
        print(f"✗ Failed to connect to master database: {e}")
        return False
    finally:
        db.close()


def main():
    """Run the full initialization."""
    print("=" * 60)
    print("SirfBill Master Database Initialization")
    print("=" * 60)
    print(f"Target database: {MASTER_DB_NAME}")
    print(f"Host: {DB_HOST}:{DB_PORT}")
    print()

    # Step 1: Create database
    print("Step 1: Create Master Database")
    if not create_master_database():
        print("✗ Failed to create master database")
        sys.exit(1)

    # Step 2: Create tables
    print("\nStep 2: Create Master Tables")
    try:
        create_master_tables()
    except Exception as e:
        print(f"✗ Failed to create tables: {e}")
        sys.exit(1)

    # Step 3: Verify
    print("\nStep 3: Verify")
    if not verify_master_db():
        sys.exit(1)

    print("\n" + "=" * 60)
    print("✓ Master database initialization complete!")
    print("=" * 60)
    print("\nNext steps:")
    print("1. Set TENANT_MODE=enabled in your environment")
    print("2. Update your routes to use get_tenant_db() dependency")
    print("3. Run tenant provisioning to create individual databases")


if __name__ == "__main__":
    main()
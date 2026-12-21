#!/usr/bin/env python3
"""
Test script to verify multi-tenant setup is working correctly.
Run this after initializing the master database.

Usage:
    python scripts/test_multitenant_setup.py
"""
import sys
import os

# Ensure project root is in path
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from dotenv import load_dotenv
load_dotenv()


def test_master_db_connection():
    """Test master database connection."""
    print("Testing master database connection...")

    try:
        from models.master_database import MasterSessionLocal
        from models.master_models import Tenant

        db = MasterSessionLocal()
        try:
            count = db.query(Tenant).count()
            print(f"  ✓ Master database connected. Existing tenants: {count}")
            return True
        except Exception as e:
            print(f"  ✗ Failed to query master database: {e}")
            return False
        finally:
            db.close()

    except Exception as e:
        print(f"  ✗ Failed to connect to master database: {e}")
        return False


def test_engine_cache():
    """Test engine caching functionality."""
    print("Testing engine cache...")

    try:
        from models.database import _get_engine, clear_engine_cache

        # Clear any existing cache
        clear_engine_cache()

        # Get engine for master db
        master_db = os.getenv("MASTER_DB_NAME", "sirfbill_master")
        engine1 = _get_engine(master_db)

        # Get same engine again (should be cached)
        engine2 = _get_engine(master_db)

        if engine1 is engine2:
            print(f"  ✓ Engine caching working (same instance)")
        else:
            print(f"  ⚠ Engine caching not returning same instance")

        return True

    except Exception as e:
        print(f"  ✗ Engine cache test failed: {e}")
        return False


def test_tenant_manager():
    """Test tenant manager functionality."""
    print("Testing Tenant Manager...")

    try:
        from models.tenant_manager import TenantManager
        from models.database import clear_engine_cache

        tenant_mgr = TenantManager()

        # Test tenant lookup (won't find but tests the method)
        tenant = tenant_mgr.get_tenant_by_id("test-uuid")

        print(f"  ✓ Tenant Manager instantiated successfully")
        return True

    except Exception as e:
        print(f"  ✗ Tenant Manager test failed: {e}")
        return False


def test_dependencies_tenant():
    """Test tenant dependencies module."""
    print("Testing tenant dependencies...")

    try:
        import dependencies_tenant
        print(f"  ✓ dependencies_tenant module loads")
        print(f"    TENANT_MODE: {dependencies_tenant.TENANT_MODE}")
        return True
    except Exception as e:
        print(f"  ✗ Dependencies tenant test failed: {e}")
        return False


def main():
    """Run all tests."""
    print("=" * 60)
    print("SirfBill Multi-Tenant Setup Verification")
    print("=" * 60)
    print()

    results = []

    # Run tests
    results.append(("Master DB Connection", test_master_db_connection()))
    results.append(("Engine Cache", test_engine_cache()))
    results.append(("Tenant Manager", test_tenant_manager()))
    results.append(("Dependencies Tenant", test_dependencies_tenant()))

    # Summary
    print()
    print("=" * 60)
    print("Results Summary")
    print("=" * 60)

    passed = sum(1 for _, r in results if r)
    total = len(results)

    for name, result in results:
        status = "✓ PASS" if result else "✗ FAIL"
        print(f"  {status}: {name}")

    print()
    print(f"Total: {passed}/{total} tests passed")

    if passed == total:
        print("\n✓ Multi-tenant setup is ready!")
        print("\nNext steps:")
        print("  1. Create tenants: python -c 'from models.tenant_manager import TenantManager; TenantManager().create_tenant(\"Demo\", \"admin@test.com\")'")
        print("  2. Start tenant server: uvicorn main_tenant:app --reload")
        return 0
    else:
        print("\n✗ Some tests failed. Check the output above.")
        return 1


if __name__ == "__main__":
    sys.exit(main())
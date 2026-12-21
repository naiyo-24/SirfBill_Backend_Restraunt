"""
Tenant-aware dependencies for multi-tenant architecture.
This module provides routing logic to direct requests to the correct database
based on the tenant identified via JWT authentication.

Usage:
    1. Add TENANT_MODE=enabled to your .env
    2. Use @tenant_required decorator or get_tenant_db dependency on routes
    3. Existing routes continue to work with single-database mode
"""
import os
import jwt
import threading
from typing import Optional, Annotated, Generator, Callable, Any
from contextlib import contextmanager
from functools import wraps
from fastapi import Depends, HTTPException, status, Request, APIRoute
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from sqlalchemy.orm import Session
from contextvars import ContextVar

# ============================================================================
# CONFIGURATION
# ============================================================================
SECRET_KEY = os.getenv("JWT_SECRET", "super-secret-manju-key-32bytes-secret-token")
ALGORITHM = "HS256"
TENANT_MODE = os.getenv("TENANT_MODE", "disabled").lower() == "enabled"

# ============================================================================
# TENANT DATABASE MANAGER (Thread-safe engine cache)
# ============================================================================
class TenantDBManager:
    """
    Manages database engines per tenant using a thread-safe cache.
    """
    def __init__(self):
        self._engines: dict = {}
        self._locks: dict = {}
        self._cache_lock = threading.Lock()

    def get_or_create_engine(self, db_name: str, db_host: str = None, db_port: str = None) -> Any:
        cache_key = f"{db_host or os.getenv('DB_HOST', 'localhost')}:{db_port or os.getenv('DB_PORT', '5432')}:{db_name}"

        with self._cache_lock:
            if cache_key not in self._engines:
                db_url = f"postgresql+psycopg2://{os.getenv('DB_USER', 'postgres')}:{os.getenv('DB_PASSWORD', 'postgres')}@{db_host or os.getenv('DB_HOST', 'localhost')}:{db_port or os.getenv('DB_PORT', '5432')}/{db_name}"
                from sqlalchemy import create_engine
                self._engines[cache_key] = create_engine(db_url, pool_pre_ping=True, pool_size=5, max_overflow=10)
                self._locks[cache_key] = threading.Lock()
            return self._engines[cache_key]

    def get_session(self, db_name: str) -> Generator[Session, None, None]:
        from sqlalchemy.orm import sessionmaker
        engine = self.get_or_create_engine(db_name)
        session_factory = sessionmaker(autocommit=False, autoflush=False, bind=engine)
        db = session_factory()
        try:
            yield db
        finally:
            db.close()

# Global instance
tenant_db_manager = TenantDBManager()

# ============================================================================
# TENANT CONTEXT (for downstream access)
# ============================================================================
_tenant_context: ContextVar = ContextVar("tenant_context", default=None)

def set_tenant_context(tenant_id: str, db_name: str):
    _tenant_context.set({"tenant_id": tenant_id, "db_name": db_name})

def get_tenant_context() -> dict:
    return _tenant_context.get({}) or {}

def clear_tenant_context():
    _tenant_context.set(None)


# ============================================================================
# TENANT-AWARE DATABASE SESSION
# ============================================================================

def get_tenant_aware_db(
    request: Request,
    master_db: Session = None,
) -> Generator[Session, None, None]:
    """
    Tenant-aware database session dependency.

    This is an alias for get_tenant_db() for API clarity.
    It extracts tenant_id from the JWT, looks up the tenant's database,
    and yields a session to that tenant's database.

    Falls back to default database if no tenant context is provided.
    """
    yield from get_tenant_db(request, master_db)

# ============================================================================
# JWT & TENANT IDENTIFICATION
# ============================================================================
security = HTTPBearer(auto_error=False)

def decode_token(token: str) -> Optional[dict]:
    try:
        return jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
    except jwt.PyJWTError:
        return None

def get_tenant_from_request(request: Request) -> Optional[str]:
    """Extract tenant_id from JWT token in request."""
    auth_header = request.headers.get("authorization") or request.headers.get("Authorization")
    if not auth_header:
        return None

    if auth_header.lower().startswith("bearer "):
        token = auth_header.split(" ", 1)[1].strip()
    else:
        token = auth_header.strip()

    payload = decode_token(token)
    return payload.get("tenant_id") if payload else None


# ============================================================================
# TENANT IDENTIFICATION HELPERS
# ============================================================================

def get_tenant_id_from_token(request: Request) -> Optional[str]:
    """
    Extract tenant_id from JWT token in request.
    Alias for get_tenant_from_request for API clarity.
    """
    return get_tenant_from_request(request)


def get_db_name_for_tenant(tenant_id: str, master_db: Session = None) -> str:
    """
    Look up the database name for a given tenant_id.

    Args:
        tenant_id: UUID string of the tenant
        master_db: Optional session to use (will create one if not provided)

    Returns:
        Database name string for the tenant

    Raises:
        HTTPException: If tenant not found or inactive
    """
    from models.master_models import Tenant

    if master_db is None:
        master_db = next(get_master_db())
        should_close = True
    else:
        should_close = False

    try:
        tenant = master_db.query(Tenant).filter(
            Tenant.id == tenant_id,
            Tenant.is_active == True
        ).first()

        if not tenant:
            raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Tenant not found")

        return tenant.db_name
    finally:
        if should_close and master_db:
            master_db.close()


# ============================================================================
# DATABASE DEPENDENCIES
# ============================================================================

def get_tenant_db(
    request: Request,
    master_db: Session = None,  # Will be injected if needed
) -> Generator[Session, None, None]:
    """
    Primary dependency for tenant-aware database sessions.
    Automatically routes to the correct tenant database.
    Falls back to default DB if no tenant context.
    """
    tenant_id = get_tenant_from_request(request)

    if not tenant_id:
        # Default database for unauthenticated/public requests
        yield from tenant_db_manager.get_session(os.getenv("DB_NAME", "sirfbill_restraunt"))
        return

    # Look up tenant's database from Master DB
    if master_db is None:
        # Lazy load master DB dependency
        from models.master_database import MasterSessionLocal
        master_db = MasterSessionLocal()
        should_close = True
    else:
        should_close = False

    try:
        from models.master_models import Tenant
        tenant = master_db.query(Tenant).filter(
            Tenant.id == tenant_id,
            Tenant.is_active == True
        ).first()

        if not tenant:
            raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Tenant not found")

        set_tenant_context(tenant_id, tenant.db_name)

        # Yield session for tenant's DB
        yield from tenant_db_manager.get_session(tenant.db_name)

    finally:
        if should_close and master_db:
            master_db.close()

def get_master_db() -> Generator[Session, None, None]:
    """Provides session to Master/Registry database."""
    from models.master_database import MasterSessionLocal
    db = MasterSessionLocal()
    try:
        yield db
    finally:
        db.close()

# ============================================================================
# DECORATOR & REQUIREMENTS
# ============================================================================

def tenant_required(func: Callable) -> Callable:
    """
    Decorator to require tenant context for a route function.
    Can be applied to route handlers.
    """
    @wraps(func)
    async def wrapper(*args, **kwargs):
        tenant_ctx = get_tenant_context()
        if not tenant_ctx.get("db_name"):
            raise HTTPException(status_code=401, detail="Tenant context required")
        return await func(*args, **kwargs)
    return wrapper

def require_tenant(func: Callable) -> Callable:
    """Alias for tenant_required."""
    return tenant_required(func)
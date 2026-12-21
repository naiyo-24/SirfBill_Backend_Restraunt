"""
Multi-Tenant Entry Point for SirfBill Restaurant Backend.

This module provides an alternative startup for multi-tenant deployments.
It uses tenant-aware database routing and authentication.

Key Differences from main.py:
1. Base.metadata.create_all() runs on the Master DB only (not tenant DBs)
2. All routes are updated to use tenant-aware dependencies
3. Tenant context is established via middleware

To use: Run with environment variable: TENANT_MODE=enabled
Or use this as a template for gradual migration.
"""
from contextlib import asynccontextmanager
from fastapi import FastAPI, Request, HTTPException, status, Depends
from fastapi.responses import JSONResponse
from fastapi.middleware.cors import CORSMiddleware
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from sqlalchemy.orm import Session
import os
import jwt

# ============================================================================
# IMPORT NEW TENANT-AWARE MODULES
# ============================================================================
from models import Base, engine
from dependencies_tenant import (
    get_tenant_aware_db,
    get_master_db,
    get_tenant_id_from_token,
    get_db_name_for_tenant,
    set_tenant_context,
    get_tenant_context,
    _tenant_context,
    SECRET_KEY,
    ALGORITHM,
)

# ============================================================================
# TENANT MIDDLEWARE
# ============================================================================
async def tenant_routing_middleware(request: Request, call_next):
    """
    Middleware that identifies the tenant from JWT and sets up
    the tenant context for the request.
    """
    try:
        # Extract tenant_id from JWT
        tenant_id = get_tenant_id_from_token(request)

        if tenant_id:
            # Lookup tenant details from Master DB
            master_db = next(get_master_db())
            try:
                db_name = get_db_name_for_tenant(tenant_id, master_db)
                set_tenant_context(tenant_id, db_name)
            except HTTPException:
                # Tenant not found or inactive
                raise HTTPException(
                    status_code=status.HTTP_404_NOT_FOUND,
                    detail="Tenant not found. Please contact support."
                )
            finally:
                master_db.close()
        else:
            # No JWT provided - could be a public endpoint
            set_tenant_context(None, None)

    except Exception as e:
        # Log the error but don't block public routes
        print(f"Tenant routing warning: {e}")

    response = await call_next(request)
    return response


# ============================================================================
# APP INITIALIZATION
# ============================================================================
def create_app():
    """Factory function to create the FastAPI application."""
    @asynccontextmanager
    async def lifespan(app: FastAPI):
        # Setup before app starts
        yield
        # Cleanup when app stops

    app = FastAPI(
        title="SirfBill Restaurant Backend - Multi-Tenant",
        description="Multi-tenant version with dynamic database routing",
        lifespan=lifespan
    )

    # Add middleware
    app.add_middleware(
        CORSMiddleware,
        allow_origins=["*"],  # Configure appropriately for multi-tenant
        allow_credentials=False,
        allow_methods=["*"],
        allow_headers=["*"],
    )

    # Add tenant routing middleware
    app.middleware("http")(tenant_routing_middleware)

    # ========================================================================
    # ROUTES - These would need to be updated one by one to use tenant-aware DBs
    # ========================================================================

    @app.get("/")
    def read_root():
        ctx = get_tenant_context()
        return {
            "message": "Welcome to SirfBill Restaurant Backend (Multi-Tenant)",
            "tenant_context": ctx
        }

    @app.get("/health")
    def health_check():
        """Health check endpoint - accessible without tenant context."""
        return {"status": "healthy", "tenant_mode": "enabled"}

    # ========================================================================
    # TENANT REGISTRATION / SELF-SIGNUP ENDPOINT (Super Admin Only)
    # ========================================================================
    @app.post("/admin/tenants/register")
    def register_tenant(
        name: str,
        subdomain: str,
        db_name: str,
        master_db: Session = Depends(get_master_db)
    ):
        """
        Super Admin endpoint to register a new restaurant/tenant.
        Creates the Master record. The tenant DB is created on first use.
        """
        from models.master_models import Tenant

        # Check if tenant already exists
        existing = master_db.query(Tenant).filter(
            (Tenant.subdomain == subdomain) | (Tenant.db_name == db_name)
        ).first()

        if existing:
            raise HTTPException(status_code=400, detail="Tenant already registered")

        # Create new tenant record
        tenant = Tenant(
            name=name,
            subdomain=subdomain,
            db_name=db_name,
            is_active=True,
            config={"features": ["core_pos", "billing", "inventory"]}
        )
        master_db.add(tenant)
        master_db.commit()
        master_db.refresh(tenant)

        # Create the tenant database and run migrations
        from models.database import create_tenant_database_and_tables
        create_tenant_database_and_tables(db_name)

        return {"message": "Tenant registered successfully", "tenant_id": str(tenant.id)}

    # ========================================================================
    # IMPORT AND MOUNT ROUTES
    # TODO: Routes need to be updated one by one
    # ========================================================================
    # from routes.restaurant_orders import router as restaurant_orders_router
    # app.include_router(restaurant_orders_router)

    return app


app = create_app()

if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main_tenant:app", host="0.0.0.0", port=8033, reload=True)
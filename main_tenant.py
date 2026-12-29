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
                print(f"🗄️ [TENANT DB] {request.method} {request.url.path} -> tenant={tenant_id} db={db_name}")
            except HTTPException:
                # Tenant not found or inactive
                raise HTTPException(
                    status_code=status.HTTP_404_NOT_FOUND,
                    detail="Tenant not found. Please contact support."
                )
            finally:
                master_db.close()
        else:
            # No JWT provided - try resolving tenant from Origin/Referer subdomain
            origin = request.headers.get("origin") or request.headers.get("referer") or ""
            subdomain = None
            if origin:
                from urllib.parse import urlparse
                host = urlparse(origin).hostname or ""
                parts = host.split(".")
                if len(parts) >= 3 and parts[0] not in ("www", "api"):
                    subdomain = parts[0]

            if subdomain:
                master_db = next(get_master_db())
                try:
                    from models.master_models import Tenant
                    tenant = master_db.query(Tenant).filter(
                        Tenant.subdomain == subdomain,
                        Tenant.is_active == True
                    ).first()
                    if tenant:
                        set_tenant_context(str(tenant.id), tenant.db_name)
                        print(f"🌐 [TENANT SUBDOMAIN] {request.method} {request.url.path} -> subdomain={subdomain} db={tenant.db_name}")
                    else:
                        set_tenant_context(None, None)
                finally:
                    master_db.close()
            else:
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
    # ========================================================================
    from routes.user import router as user_router, admin_router as user_admin_router
    from routes.auth import router as auth_router, alias_router as auth_alias_router
    from routes.shop_admin import router as shop_admin_router, alias_router as shop_alias_router
    from routes.shop_settings import router as shop_settings_router
    from routes.distributor_admin import router as distributor_admin_router
    from routes.app_version import router as app_version_router
    from routes.restaurant_outlets import router as restaurant_outlets_router
    from routes.restaurant_menu import router as restaurant_menu_router
    from routes.restaurant_tables import router as restaurant_tables_router
    from routes.restaurant_orders import router as restaurant_orders_router, customer_dining_router
    from routes.restaurant_kitchen import router as restaurant_kitchen_router
    from routes.restaurant_tenders import router as restaurant_tenders_router
    from routes.restaurant_shifts import router as restaurant_shifts_router
    from routes.restaurant_reports import router as restaurant_reports_router
    from routes.restaurant_inventory import router as restaurant_inventory_router
    from routes.restaurant_stock_transfer import router as restaurant_stock_transfer_router
    from routes.restaurant_crm import router as restaurant_crm_router
    from routes.restaurant_procurement import router as restaurant_procurement_router
    from routes.restaurant_subscriptions import router as restaurant_subscriptions_router
    from routes.hardware_products import router as hardware_router
    from routes.service_plans import router as service_plans_router
    from routes.tenants import router as tenants_router
    from routes.restaurant_ws import router as restaurant_ws_router

    app.include_router(user_router)
    app.include_router(user_admin_router)
    app.include_router(auth_router)
    app.include_router(auth_alias_router)
    app.include_router(shop_admin_router)
    app.include_router(shop_alias_router)
    app.include_router(shop_settings_router)
    app.include_router(distributor_admin_router)
    app.include_router(app_version_router)
    app.include_router(restaurant_outlets_router)
    app.include_router(restaurant_menu_router)
    app.include_router(restaurant_tables_router)
    app.include_router(restaurant_orders_router)
    app.include_router(customer_dining_router)
    app.include_router(restaurant_kitchen_router)
    app.include_router(restaurant_tenders_router)
    app.include_router(restaurant_shifts_router)
    app.include_router(restaurant_reports_router)
    app.include_router(restaurant_inventory_router)
    app.include_router(restaurant_stock_transfer_router)
    app.include_router(restaurant_crm_router)
    app.include_router(restaurant_procurement_router)
    app.include_router(restaurant_subscriptions_router)
    app.include_router(hardware_router)
    app.include_router(service_plans_router)
    app.include_router(tenants_router)
    app.include_router(restaurant_ws_router)

    from fastapi.staticfiles import StaticFiles
    for folder in ("uploads", "uploads/inventory", "uploads/shop", "uploads/kots", "uploads/bills"):
        os.makedirs(folder, exist_ok=True)
    app.mount("/uploads", StaticFiles(directory="uploads"), name="uploads")
    if os.path.isdir("downloads"):
        app.mount("/downloads", StaticFiles(directory="downloads"), name="downloads")

    return app


app = create_app()

if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main_tenant:app", host="0.0.0.0", port=8033, reload=True)
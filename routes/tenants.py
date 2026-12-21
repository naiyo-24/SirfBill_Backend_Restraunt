import hashlib
from typing import Optional
from fastapi import APIRouter, HTTPException, status
from pydantic import BaseModel

from services.tenant_provisioning import provision_new_tenant

router = APIRouter(
    prefix="/api/tenants",
    tags=["SaaS Tenant Provisioning"]
)


class TenantRegisterRequest(BaseModel):
    restaurant_name: str
    admin_name: str
    admin_phone: str
    admin_email: str
    admin_password: str
    subdomain: Optional[str] = None


@router.post("/register", status_code=status.HTTP_201_CREATED)
def register_and_provision_tenant(payload: TenantRegisterRequest):
    """
    Registers a new independent restaurant client, automatically creates its
    dedicated PostgreSQL database (sirfbill_<restaurant_name>), initializes all tables,
    and registers it in sirfbill_master.
    """
    try:
        hashed_pw = hashlib.sha256(payload.admin_password.encode("utf-8")).hexdigest()
        result = provision_new_tenant(
            restaurant_name=payload.restaurant_name,
            admin_name=payload.admin_name,
            admin_phone=payload.admin_phone,
            admin_email=payload.admin_email,
            hashed_password=hashed_pw,
            subdomain=payload.subdomain,
        )
        return result
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Tenant provisioning failed: {str(e)}"
        )

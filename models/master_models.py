import uuid
from sqlalchemy import Column, String, Boolean, DateTime, JSON, Integer, Numeric
from sqlalchemy.dialects.postgresql import UUID
from datetime import datetime
from .master_database import MasterBase

class Tenant(MasterBase):
    """
    Master Registry of all Client Restaurants.
    Each record maps a tenant to a specific physical database.
    """
    __tablename__ = "tenants"

    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    name = Column(String(255), nullable=False)

    # Identification for routing
    subdomain = Column(String(100), unique=True, index=True) # e.g. 'burgerking'
    custom_domain = Column(String(255), unique=True, index=True, nullable=True)

    # Database Routing Information
    db_name = Column(String(100), nullable=False, unique=True) # e.g. 'sirf_db_001'
    db_host = Column(String(100), default="localhost") # Shared host or dedicated
    db_port = Column(Integer, default=5432)

    # Status & Subscription Metadata
    is_active = Column(Boolean, default=True)
    schema_version = Column(String(50), default="1.0.0")

    # Billing & Tax Configuration
    gst_applicable = Column(Boolean, default=False)
    discount_pct = Column(Numeric(5, 2), nullable=True)

    # Configuration (e.g. specific features enabled for this tenant)
    config = Column(JSON, default={})

    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

    def __repr__(self):
        return f"<Tenant(name='{self.name}', db='{self.db_name}')>"

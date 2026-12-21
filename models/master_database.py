import os
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker, declarative_base
from dotenv import load_dotenv

load_dotenv()

# Master DB - Central Registry for all Tenants
# In production, this can be the same Postgres instance but a different DB name (e.g., 'sirfbill_master')
DB_USER = os.getenv("DB_USER", "postgres")
DB_PASSWORD = os.getenv("DB_PASSWORD", "postgres")
DB_HOST = os.getenv("DB_HOST", "localhost")
DB_PORT = os.getenv("DB_PORT", "5432")
MASTER_DB_NAME = os.getenv("MASTER_DB_NAME", "sirfbill_master")

SQLALCHEMY_MASTER_DATABASE_URL = f"postgresql+psycopg2://{DB_USER}:{DB_PASSWORD}@{DB_HOST}:{DB_PORT}/{MASTER_DB_NAME}"

master_engine = create_engine(
    SQLALCHEMY_MASTER_DATABASE_URL,
    pool_pre_ping=True,
    pool_size=5,
    max_overflow=10
)

MasterSessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=master_engine)
MasterBase = declarative_base()

def get_master_db():
    db = MasterSessionLocal()
    try:
        yield db
    finally:
        db.close()

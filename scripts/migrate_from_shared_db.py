"""
Migrate existing restaurants (shops) from the shared `sirfbill_restraunt` database
into their own dedicated tenant databases (`sirfbill_<shop_name>`) and register
them in `sirfbill_master`.

Usage (inside the backend container on the server):
    python scripts/migrate_from_shared_db.py
    python scripts/migrate_from_shared_db.py --source-db sirfbill_restraunt
"""

import argparse
import uuid
import sqlalchemy as sa
from sqlalchemy import text
from sqlalchemy.dialects.postgresql import insert as pg_insert

from models import Base
from services.tenant_provisioning import _get_pg_params, slugify_db_name


def _pg_url(host: str, port: str, user: str, password: str, db_name: str) -> str:
    return f"postgresql+psycopg2://{user}:{password}@{host}:{port}/{db_name}"


def _ensure_database(admin_engine: sa.Engine, db_name: str) -> None:
    with admin_engine.connect().execution_options(isolation_level="AUTOCOMMIT") as conn:
        exists = conn.execute(
            text("SELECT 1 FROM pg_database WHERE datname = :name"),
            {"name": db_name},
        ).scalar()
        if not exists:
            conn.execute(text(f'CREATE DATABASE "{db_name}"'))


def _sync_sequences(conn: sa.Connection) -> None:
    seqs = conn.execute(
        text(
            "SELECT sequence_name, "
            "replace(sequence_name, '_id_seq', '') AS table_name "
            "FROM information_schema.sequences WHERE sequence_schema = 'public'"
        )
    ).fetchall()
    for seq_name, table_name in seqs:
        if seq_name.endswith("_id_seq"):
            conn.execute(
                text(
                    f"SELECT setval('public.{seq_name}', "
                    f"COALESCE((SELECT MAX(id) FROM public.\"{table_name}\"), 1), true)"
                )
            )


def migrate_shop(
    src_engine: sa.Engine,
    master_engine: sa.Engine,
    admin_engine: sa.Engine,
    host: str,
    port: str,
    user: str,
    password: str,
    shop_row: dict,
) -> None:
    shop_id = shop_row["id"]
    shop_name = shop_row.get("name") or f"shop_{shop_id}"
    target_db = slugify_db_name(shop_name)
    subdomain = target_db.replace("sirfbill_", "").replace("_", "-")

    print(f"\n--- Migrating '{shop_name}' (shop_id={shop_id}) -> {target_db} ---")
    _ensure_database(admin_engine, target_db)

    target_engine = sa.create_engine(_pg_url(host, port, user, password, target_db))
    Base.metadata.create_all(bind=target_engine)

    total_rows = 0
    with src_engine.connect() as src_conn, target_engine.begin() as tgt_conn:
        tgt_conn.execute(text("SET session_replication_role = 'replica'"))

        # Clear target tables so re-runs are idempotent and clean
        for table in reversed(Base.metadata.sorted_tables):
            tgt_conn.execute(text(f'TRUNCATE TABLE public."{table.name}" CASCADE'))

        # Collect IDs belonging to this shop for child-table filtering
        outlet_ids = [
            r[0]
            for r in src_conn.execute(
                text("SELECT id FROM public.restaurant_outlets WHERE shop_id = :sid"),
                {"sid": shop_id},
            ).fetchall()
        ]
        if shop_id not in outlet_ids:
            outlet_ids.append(shop_id)
        order_ids = []
        ticket_ids = []

        SHARED_LOOKUP_TABLES = {"hardware_products", "service_plans", "subscription_plans"}

        for table in Base.metadata.sorted_tables:
            cols = [c.name for c in table.columns]
            if table.name == "shops":
                query = sa.select(table).where(table.c.id == shop_id)
            elif "shop_id" in cols:
                query = sa.select(table).where(table.c.shop_id == shop_id)
            elif "tenant_id" in cols:
                query = sa.select(table).where(table.c.tenant_id == shop_id)
            elif "outlet_id" in cols:
                if not outlet_ids:
                    continue
                query = sa.select(table).where(table.c.outlet_id.in_(outlet_ids))
            elif "order_id" in cols:
                if not order_ids:
                    continue
                query = sa.select(table).where(table.c.order_id.in_(order_ids))
            elif "ticket_id" in cols:
                if not ticket_ids:
                    continue
                query = sa.select(table).where(table.c.ticket_id.in_(ticket_ids))
            elif table.name in SHARED_LOOKUP_TABLES:
                query = sa.select(table)
            else:
                continue

            rows = [dict(r._mapping) for r in src_conn.execute(query).fetchall()]
            if not rows:
                continue

            if table.name == "restaurant_orders":
                order_ids = [r["id"] for r in rows]
            elif table.name == "restaurant_kitchen_tickets":
                ticket_ids = [r["id"] for r in rows]

            stmt = pg_insert(table).values(rows).on_conflict_do_nothing()
            tgt_conn.execute(stmt)
            total_rows += len(rows)
            print(f"  {table.name}: {len(rows)} rows")

        tgt_conn.execute(text("SET session_replication_role = 'origin'"))
        _sync_sequences(tgt_conn)

    with master_engine.begin() as m_conn:
        m_conn.execute(
            text(
                "INSERT INTO public.tenants (id, name, subdomain, db_name, is_active) "
                "VALUES (:id, :name, :subdomain, :db_name, true) "
                "ON CONFLICT (db_name) DO NOTHING"
            ),
            {
                "id": str(uuid.uuid4()),
                "name": shop_name,
                "subdomain": subdomain,
                "db_name": target_db,
            },
        )

    print(f"Done: {shop_name} ({total_rows} total rows copied) -> {target_db}")


def main() -> None:
    parser = argparse.ArgumentParser(description="Migrate shops from shared DB to tenant DBs.")
    parser.add_argument("--source-db", default="sirfbill_restraunt", help="Source shared DB name")
    args = parser.parse_args()

    host, port, user, password, master_db = _get_pg_params()
    admin_engine = sa.create_engine(_pg_url(host, port, user, password, "postgres"))
    src_engine = sa.create_engine(_pg_url(host, port, user, password, args.source_db))
    master_engine = sa.create_engine(_pg_url(host, port, user, password, master_db))

    with src_engine.connect() as conn:
        shops = [dict(r._mapping) for r in conn.execute(text("SELECT * FROM public.shops")).fetchall()]

    if not shops:
        print(f"No shops found in {args.source_db}.")
        return

    print(f"Found {len(shops)} shop(s) in {args.source_db}.")
    for shop in shops:
        migrate_shop(src_engine, master_engine, admin_engine, host, port, user, password, shop)


if __name__ == "__main__":
    main()

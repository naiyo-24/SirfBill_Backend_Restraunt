--
-- PostgreSQL database dump
--

\restrict xXHbXnXvpJ7FFTP5C6fYN7tQh0ajggYWpaN6RCtzsUfG70QD4iurZBWsonQlXbn

-- Dumped from database version 15.20
-- Dumped by pg_dump version 15.20

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: pg_trgm; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pg_trgm WITH SCHEMA public;


--
-- Name: EXTENSION pg_trgm; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION pg_trgm IS 'text similarity measurement and index searching based on trigrams';


--
-- Name: uuid-ossp; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA public;


--
-- Name: EXTENSION "uuid-ossp"; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION "uuid-ossp" IS 'generate universally unique identifiers (UUIDs)';


--
-- Name: trg_prevent_stock_ledger_mutation(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.trg_prevent_stock_ledger_mutation() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
            BEGIN
                RAISE EXCEPTION 'restaurant_stock_ledger is append-only. Updates and deletions are strictly forbidden. Use REVERSAL transactions instead.';
            END;
            $$;


ALTER FUNCTION public.trg_prevent_stock_ledger_mutation() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: alembic_version; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.alembic_version (
    version_num character varying(32) NOT NULL
);


ALTER TABLE public.alembic_version OWNER TO postgres;

--
-- Name: distributors; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.distributors (
    id uuid NOT NULL,
    tenant_id uuid,
    shop_id uuid,
    name character varying NOT NULL,
    contact_person character varying,
    phone character varying,
    email character varying,
    address text,
    gstin character varying,
    notes text,
    is_active boolean,
    created_at timestamp without time zone
);


ALTER TABLE public.distributors OWNER TO postgres;

--
-- Name: hardware_orders; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.hardware_orders (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tenant_id uuid NOT NULL,
    outlet_id uuid,
    product_id uuid,
    order_number character varying(50) NOT NULL,
    quantity integer NOT NULL,
    unit_price numeric(10,2) NOT NULL,
    total_price numeric(10,2) NOT NULL,
    contact_name character varying(150) NOT NULL,
    contact_phone character varying(30) NOT NULL,
    contact_email character varying(120),
    shipping_address text,
    city character varying(100),
    state character varying(100),
    pincode character varying(20),
    status character varying(30) NOT NULL,
    payment_status character varying(30) NOT NULL,
    payment_method character varying(50),
    payment_reference character varying(100),
    tracking_number character varying(100),
    courier_partner character varying(100),
    notes text,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    plan_id character varying(100),
    plan_name character varying(150),
    plan_price numeric(10,2) NOT NULL,
    order_type character varying(30) NOT NULL,
    order_source character varying(30) NOT NULL
);


ALTER TABLE public.hardware_orders OWNER TO postgres;

--
-- Name: hardware_products; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.hardware_products (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    sku character varying(50) NOT NULL,
    name character varying(200) NOT NULL,
    category character varying(50) NOT NULL,
    brand character varying(100) NOT NULL,
    model_number character varying(100),
    short_description text,
    description text,
    specifications json NOT NULL,
    features json NOT NULL,
    price numeric(10,2) NOT NULL,
    mrp numeric(10,2),
    discount_pct numeric(5,2) NOT NULL,
    tax_rate numeric(5,2) NOT NULL,
    primary_image_url text,
    images json NOT NULL,
    stock_quantity integer NOT NULL,
    in_stock boolean NOT NULL,
    warranty_months integer NOT NULL,
    is_popular boolean NOT NULL,
    is_featured boolean NOT NULL,
    is_active boolean NOT NULL,
    sort_order integer NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    offer_price numeric(10,2)
);


ALTER TABLE public.hardware_products OWNER TO postgres;

--
-- Name: restaurant_audit_events; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.restaurant_audit_events (
    id uuid NOT NULL,
    outlet_id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    actor_id uuid,
    action character varying(50) NOT NULL,
    entity_name character varying(50) NOT NULL,
    entity_id character varying(100) NOT NULL,
    reason character varying(255),
    before_state json,
    after_state json,
    created_at timestamp without time zone NOT NULL
);


ALTER TABLE public.restaurant_audit_events OWNER TO postgres;

--
-- Name: restaurant_crm_notifications; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.restaurant_crm_notifications (
    id uuid NOT NULL,
    customer_id uuid,
    outlet_id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    channel character varying(20) NOT NULL,
    event_type character varying(40) NOT NULL,
    recipient character varying(120) NOT NULL,
    message_body text NOT NULL,
    status character varying(20) NOT NULL,
    provider_ref character varying(100),
    created_at timestamp without time zone NOT NULL,
    sent_at timestamp without time zone NOT NULL
);


ALTER TABLE public.restaurant_crm_notifications OWNER TO postgres;

--
-- Name: restaurant_customer_ledger; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.restaurant_customer_ledger (
    id uuid NOT NULL,
    outlet_id uuid,
    customer_id uuid NOT NULL,
    tenant_id uuid,
    order_id uuid,
    ledger_type character varying(30) NOT NULL,
    transaction_type character varying(30) NOT NULL,
    points_delta integer NOT NULL,
    amount numeric(12,2) NOT NULL,
    balance_after numeric(12,2) NOT NULL,
    payment_mode character varying(50),
    reason character varying(100),
    notes text,
    idempotency_key character varying(100),
    created_at timestamp without time zone NOT NULL
);


ALTER TABLE public.restaurant_customer_ledger OWNER TO postgres;

--
-- Name: restaurant_customers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.restaurant_customers (
    id uuid NOT NULL,
    outlet_id uuid NOT NULL,
    home_outlet_id uuid,
    tenant_id uuid NOT NULL,
    name character varying(150) NOT NULL,
    phone character varying(20) NOT NULL,
    email character varying(120),
    dob date,
    anniversary date,
    gst_number character varying(20),
    preferences json,
    tags json,
    total_visits integer NOT NULL,
    total_spent numeric(12,2) NOT NULL,
    avg_order_value numeric(10,2) NOT NULL,
    last_visit_at timestamp without time zone,
    loyalty_points integer NOT NULL,
    credit_balance numeric(12,2) NOT NULL,
    credit_limit numeric(12,2) NOT NULL,
    opt_in_marketing boolean NOT NULL,
    notes text,
    is_active boolean NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


ALTER TABLE public.restaurant_customers OWNER TO postgres;

--
-- Name: restaurant_grn; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.restaurant_grn (
    id uuid NOT NULL,
    outlet_id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    po_id uuid,
    supplier_id uuid NOT NULL,
    grn_number character varying(50) NOT NULL,
    supplier_invoice_no character varying(100),
    invoice_date date,
    invoice_document_url character varying(500),
    received_date timestamp without time zone NOT NULL,
    received_by_id uuid,
    total_amount numeric(12,2) NOT NULL,
    payment_status character varying(30) NOT NULL,
    remarks text,
    created_at timestamp without time zone NOT NULL
);


ALTER TABLE public.restaurant_grn OWNER TO postgres;

--
-- Name: restaurant_grn_items; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.restaurant_grn_items (
    id uuid NOT NULL,
    grn_id uuid NOT NULL,
    ingredient_id uuid NOT NULL,
    po_item_id uuid,
    quantity_received numeric(12,3) NOT NULL,
    quantity_rejected numeric(12,3) NOT NULL,
    rejection_reason character varying(255),
    unit character varying(20) NOT NULL,
    unit_price numeric(10,2) NOT NULL,
    tax_rate numeric(5,2) NOT NULL,
    tax_amount numeric(10,2) NOT NULL,
    total_price numeric(12,2) NOT NULL,
    batch_number character varying(50),
    expiry_date date
);


ALTER TABLE public.restaurant_grn_items OWNER TO postgres;

--
-- Name: restaurant_ingredient_categories; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.restaurant_ingredient_categories (
    id uuid NOT NULL,
    outlet_id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    name character varying(100) NOT NULL,
    code character varying(50),
    storage_zone_temp character varying(150),
    color_code character varying(30),
    icon character varying(50),
    description text,
    sort_order integer NOT NULL,
    is_active boolean NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


ALTER TABLE public.restaurant_ingredient_categories OWNER TO postgres;

--
-- Name: restaurant_ingredients; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.restaurant_ingredients (
    id uuid NOT NULL,
    outlet_id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    category_id uuid,
    name character varying(150) NOT NULL,
    sku character varying(50),
    unit character varying(20) NOT NULL,
    storage_zone character varying(100),
    storage_location character varying(100),
    current_stock numeric(12,3) NOT NULL,
    reorder_level numeric(12,3) NOT NULL,
    cost_per_unit numeric(10,2) NOT NULL,
    purchase_uom character varying(20),
    recipe_uom character varying(20),
    uom_conversion_factor numeric(12,4),
    min_par_level numeric(12,3),
    ideal_par_level numeric(12,3),
    cost_per_purchase_unit numeric(10,2),
    primary_supplier_id uuid,
    is_perishable boolean NOT NULL,
    shelf_life_days integer,
    last_restocked_at timestamp without time zone,
    image_url text,
    is_active boolean NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


ALTER TABLE public.restaurant_ingredients OWNER TO postgres;

--
-- Name: restaurant_kitchen_events; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.restaurant_kitchen_events (
    id uuid NOT NULL,
    ticket_id uuid NOT NULL,
    actor_id uuid,
    from_status character varying(30),
    to_status character varying(30) NOT NULL,
    notes text,
    created_at timestamp without time zone NOT NULL
);


ALTER TABLE public.restaurant_kitchen_events OWNER TO postgres;

--
-- Name: restaurant_kitchen_ticket_items; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.restaurant_kitchen_ticket_items (
    id uuid NOT NULL,
    ticket_id uuid NOT NULL,
    order_line_id uuid NOT NULL,
    item_name character varying(150) NOT NULL,
    variant_name character varying(50) NOT NULL,
    quantity integer NOT NULL,
    modifiers_summary text,
    special_instructions text,
    status character varying(30) NOT NULL
);


ALTER TABLE public.restaurant_kitchen_ticket_items OWNER TO postgres;

--
-- Name: restaurant_kitchen_tickets; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.restaurant_kitchen_tickets (
    id uuid NOT NULL,
    order_id uuid NOT NULL,
    ticket_number character varying(50) NOT NULL,
    station character varying(50) NOT NULL,
    status character varying(30) NOT NULL,
    server_user_id uuid,
    notes text,
    is_reprint boolean NOT NULL,
    reprint_count integer NOT NULL,
    created_at timestamp without time zone NOT NULL,
    completed_at timestamp without time zone
);


ALTER TABLE public.restaurant_kitchen_tickets OWNER TO postgres;

--
-- Name: restaurant_loyalty_rules; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.restaurant_loyalty_rules (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    outlet_id uuid,
    earn_per_rupees numeric(10,2) NOT NULL,
    point_value_inr numeric(10,2) NOT NULL,
    min_order_for_redeem numeric(10,2) NOT NULL,
    max_redeem_pct numeric(5,2) NOT NULL,
    points_expiry_days integer NOT NULL,
    is_active boolean NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


ALTER TABLE public.restaurant_loyalty_rules OWNER TO postgres;

--
-- Name: restaurant_menu_categories; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.restaurant_menu_categories (
    id uuid NOT NULL,
    outlet_id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    name character varying(100) NOT NULL,
    description text,
    icon_emoji character varying(50),
    sort_order integer NOT NULL,
    is_active boolean NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


ALTER TABLE public.restaurant_menu_categories OWNER TO postgres;

--
-- Name: restaurant_menu_items; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.restaurant_menu_items (
    id uuid NOT NULL,
    outlet_id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    category_id uuid,
    name character varying(150) NOT NULL,
    short_code character varying(30),
    description text,
    image_url character varying,
    item_type character varying(20) NOT NULL,
    prep_station character varying(50) NOT NULL,
    tax_rate numeric(5,2) NOT NULL,
    price numeric(10,2),
    takeaway_price numeric(10,2),
    delivery_price numeric(10,2),
    variant_prices json,
    badge character varying(50),
    is_available boolean NOT NULL,
    is_active boolean NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    addons jsonb DEFAULT '[]'::jsonb
);


ALTER TABLE public.restaurant_menu_items OWNER TO postgres;

--
-- Name: restaurant_modifier_groups; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.restaurant_modifier_groups (
    id uuid NOT NULL,
    outlet_id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    name character varying(100) NOT NULL,
    description text,
    min_selection integer NOT NULL,
    max_selection integer NOT NULL,
    is_active boolean NOT NULL,
    options json NOT NULL,
    applicable_item_ids json NOT NULL,
    created_at timestamp without time zone NOT NULL
);


ALTER TABLE public.restaurant_modifier_groups OWNER TO postgres;

--
-- Name: restaurant_order_lines; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.restaurant_order_lines (
    id uuid NOT NULL,
    order_id uuid NOT NULL,
    item_id uuid,
    item_name character varying(150) NOT NULL,
    variant_name character varying(50) NOT NULL,
    prep_station character varying(50) NOT NULL,
    quantity integer NOT NULL,
    unit_price numeric(10,2) NOT NULL,
    modifier_price numeric(10,2) NOT NULL,
    discount_amount numeric(10,2) NOT NULL,
    tax_rate numeric(5,2) NOT NULL,
    tax_amount numeric(10,2) NOT NULL,
    line_total numeric(10,2) NOT NULL,
    selected_modifiers json,
    special_instructions text,
    kot_status character varying(30) NOT NULL,
    created_at timestamp without time zone NOT NULL
);


ALTER TABLE public.restaurant_order_lines OWNER TO postgres;

--
-- Name: restaurant_orders; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.restaurant_orders (
    id uuid NOT NULL,
    outlet_id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    order_number character varying(50) NOT NULL,
    order_type character varying(30) NOT NULL,
    status character varying(30) NOT NULL,
    table_id uuid,
    customer_id uuid,
    customer_name character varying(150),
    customer_phone character varying(20),
    waiter_id uuid,
    shift_id uuid,
    subtotal numeric(10,2) NOT NULL,
    discount_amount numeric(10,2) NOT NULL,
    discount_reason character varying(200),
    tax_amount numeric(10,2) NOT NULL,
    rounding_adjustment numeric(10,2) NOT NULL,
    grand_total numeric(10,2) NOT NULL,
    paid_amount numeric(10,2) NOT NULL,
    payment_method character varying(50),
    notes text,
    version integer NOT NULL,
    idempotency_key character varying(100),
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


ALTER TABLE public.restaurant_orders OWNER TO postgres;

--
-- Name: restaurant_outlets; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.restaurant_outlets (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    shop_id uuid,
    name character varying(150) NOT NULL,
    code character varying(50),
    timezone character varying(50) NOT NULL,
    currency character varying(10) NOT NULL,
    service_settings json,
    allow_negative_stock boolean NOT NULL,
    is_active boolean NOT NULL,
    address text,
    city character varying(100),
    state character varying(100),
    pin_code character varying(20),
    country character varying(100),
    phone character varying(50),
    email character varying(120),
    outlet_type character varying(100),
    gstin character varying(50),
    fssai character varying(50),
    invoice_prefix character varying(50),
    tax_rate numeric(5,2),
    opening_time character varying(20),
    closing_time character varying(20),
    weekly_closing character varying(50),
    description text,
    logo_url character varying,
    upi_id character varying(100),
    bank_name character varying(100),
    bank_account_no character varying(50),
    bank_ifsc character varying(30),
    bank_branch character varying(100),
    bank_account_name character varying(150),
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


ALTER TABLE public.restaurant_outlets OWNER TO postgres;

--
-- Name: restaurant_purchase_order_items; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.restaurant_purchase_order_items (
    id uuid NOT NULL,
    po_id uuid NOT NULL,
    ingredient_id uuid NOT NULL,
    quantity_ordered numeric(12,3) NOT NULL,
    quantity_received numeric(12,3) NOT NULL,
    unit character varying(20) NOT NULL,
    unit_price numeric(10,2) NOT NULL,
    tax_rate numeric(5,2) NOT NULL,
    tax_amount numeric(10,2) NOT NULL,
    total_price numeric(12,2) NOT NULL,
    notes character varying(255)
);


ALTER TABLE public.restaurant_purchase_order_items OWNER TO postgres;

--
-- Name: restaurant_purchase_orders; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.restaurant_purchase_orders (
    id uuid NOT NULL,
    outlet_id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    supplier_id uuid NOT NULL,
    po_number character varying(50) NOT NULL,
    status character varying(30) NOT NULL,
    order_date date NOT NULL,
    expected_delivery_date date,
    subtotal numeric(12,2) NOT NULL,
    tax_amount numeric(12,2) NOT NULL,
    total_amount numeric(12,2) NOT NULL,
    delivery_address text,
    notes text,
    created_by_id uuid,
    approved_by_id uuid,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


ALTER TABLE public.restaurant_purchase_orders OWNER TO postgres;

--
-- Name: restaurant_recipes; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.restaurant_recipes (
    id uuid NOT NULL,
    outlet_id uuid,
    item_id uuid,
    modifier_option_id uuid,
    produced_ingredient_id uuid,
    variant_name character varying(50) NOT NULL,
    yield_servings numeric(6,2) NOT NULL,
    instructions text,
    items json NOT NULL,
    created_at timestamp without time zone NOT NULL
);


ALTER TABLE public.restaurant_recipes OWNER TO postgres;

--
-- Name: restaurant_refunds; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.restaurant_refunds (
    id uuid NOT NULL,
    tender_id uuid NOT NULL,
    order_id uuid NOT NULL,
    amount numeric(10,2) NOT NULL,
    reason text NOT NULL,
    authorized_by uuid,
    created_at timestamp without time zone NOT NULL
);


ALTER TABLE public.restaurant_refunds OWNER TO postgres;

--
-- Name: restaurant_shifts; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.restaurant_shifts (
    id uuid NOT NULL,
    outlet_id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    cashier_id uuid,
    status character varying(30) NOT NULL,
    opened_at timestamp without time zone NOT NULL,
    closed_at timestamp without time zone,
    opening_cash numeric(10,2) NOT NULL,
    counted_cash numeric(10,2),
    expected_cash numeric(10,2),
    variance numeric(10,2),
    notes text
);


ALTER TABLE public.restaurant_shifts OWNER TO postgres;

--
-- Name: restaurant_stock_audit_items; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.restaurant_stock_audit_items (
    id uuid NOT NULL,
    audit_id uuid NOT NULL,
    ingredient_id uuid NOT NULL,
    ingredient_name character varying(150),
    recipe_uom character varying(20) NOT NULL,
    purchase_uom character varying(20),
    input_uom character varying(20),
    previous_stock numeric(12,3) NOT NULL,
    expected_stock numeric(12,3),
    physical_count numeric(12,3) NOT NULL,
    raw_input_count numeric(12,3),
    variance numeric(12,3) NOT NULL,
    unit_cost_at_time numeric(12,4) NOT NULL,
    variance_rupees numeric(12,2) NOT NULL,
    status character varying(20) NOT NULL,
    notes text,
    created_at timestamp without time zone NOT NULL
);


ALTER TABLE public.restaurant_stock_audit_items OWNER TO postgres;

--
-- Name: restaurant_stock_audits; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.restaurant_stock_audits (
    id uuid NOT NULL,
    batch_code character varying(100) NOT NULL,
    outlet_id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    auditor_id uuid,
    audit_date date NOT NULL,
    audit_started_at timestamp without time zone,
    notes text,
    total_items_audited integer NOT NULL,
    items_adjusted integer NOT NULL,
    total_surplus_rupees numeric(12,2) NOT NULL,
    total_deficit_rupees numeric(12,2) NOT NULL,
    net_variance_rupees numeric(12,2) NOT NULL,
    created_at timestamp without time zone NOT NULL
);


ALTER TABLE public.restaurant_stock_audits OWNER TO postgres;

--
-- Name: restaurant_stock_ledger; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.restaurant_stock_ledger (
    id uuid NOT NULL,
    ingredient_id uuid NOT NULL,
    outlet_id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    signed_quantity numeric(12,3) NOT NULL,
    unit_cost_at_time numeric(12,4) NOT NULL,
    total_cost numeric(12,2) NOT NULL,
    reason character varying(50) NOT NULL,
    source_type character varying(50),
    source_id character varying(100),
    actor_id uuid,
    notes text,
    created_at timestamp without time zone NOT NULL
);


ALTER TABLE public.restaurant_stock_ledger OWNER TO postgres;

--
-- Name: restaurant_stock_transfer_items; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.restaurant_stock_transfer_items (
    id uuid NOT NULL,
    transfer_id uuid NOT NULL,
    ingredient_id uuid NOT NULL,
    destination_ingredient_id uuid,
    ingredient_name character varying(150) NOT NULL,
    sku character varying(50),
    unit character varying(20) NOT NULL,
    quantity_requested numeric(12,3) NOT NULL,
    quantity_dispatched numeric(12,3) NOT NULL,
    quantity_received numeric(12,3) NOT NULL,
    quantity_variance numeric(12,3) NOT NULL,
    unit_cost numeric(12,4) NOT NULL,
    total_cost numeric(12,2) NOT NULL,
    variance_reason character varying(255),
    batch_number character varying(100),
    expiry_date timestamp without time zone,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


ALTER TABLE public.restaurant_stock_transfer_items OWNER TO postgres;

--
-- Name: restaurant_stock_transfers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.restaurant_stock_transfers (
    id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    transfer_number character varying(50) NOT NULL,
    transfer_type character varying(30) NOT NULL,
    from_outlet_id uuid NOT NULL,
    to_outlet_id uuid NOT NULL,
    from_station character varying(100),
    to_station character varying(100),
    status character varying(30) NOT NULL,
    initiated_by_id uuid,
    dispatched_by_id uuid,
    received_by_id uuid,
    dispatched_at timestamp without time zone,
    received_at timestamp without time zone,
    vehicle_number character varying(50),
    driver_name character varying(100),
    driver_phone character varying(50),
    sender_signature text,
    driver_signature text,
    receiver_signature text,
    total_items integer NOT NULL,
    total_valuation numeric(12,2) NOT NULL,
    notes text,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


ALTER TABLE public.restaurant_stock_transfers OWNER TO postgres;

--
-- Name: restaurant_suppliers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.restaurant_suppliers (
    id uuid NOT NULL,
    outlet_id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    name character varying(150) NOT NULL,
    code character varying(50),
    contact_person character varying(100),
    phone character varying(30),
    email character varying(120),
    address text,
    gstin character varying(50),
    fssai character varying(50),
    payment_terms character varying(50),
    bank_details json,
    notes text,
    is_active boolean NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


ALTER TABLE public.restaurant_suppliers OWNER TO postgres;

--
-- Name: restaurant_tables; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.restaurant_tables (
    id uuid NOT NULL,
    outlet_id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    table_code character varying(50) NOT NULL,
    section character varying(50) NOT NULL,
    capacity integer NOT NULL,
    status character varying(30) NOT NULL,
    is_active boolean NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


ALTER TABLE public.restaurant_tables OWNER TO postgres;

--
-- Name: restaurant_tenders; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.restaurant_tenders (
    id uuid NOT NULL,
    order_id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    method character varying(30) NOT NULL,
    amount numeric(10,2) NOT NULL,
    reference character varying(100),
    status character varying(30) NOT NULL,
    cashier_id uuid,
    idempotency_key character varying(100),
    created_at timestamp without time zone NOT NULL
);


ALTER TABLE public.restaurant_tenders OWNER TO postgres;

--
-- Name: service_plans; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.service_plans (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    category character varying(50) NOT NULL,
    plan_code character varying(50) NOT NULL,
    badge character varying(50),
    name character varying(120) NOT NULL,
    description text,
    price numeric(10,2) NOT NULL,
    gst_applicable boolean NOT NULL,
    gst_rate numeric(5,2) NOT NULL,
    currency character varying(10) NOT NULL,
    features json NOT NULL,
    sort_order integer NOT NULL,
    is_active boolean NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    offer_price numeric(10,2)
);


ALTER TABLE public.service_plans OWNER TO postgres;

--
-- Name: shop_settings; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.shop_settings (
    id uuid NOT NULL,
    shop_id uuid,
    shop_name character varying,
    tagline character varying,
    address text,
    phone character varying,
    landline character varying,
    email character varying,
    gst_number character varying,
    drug_licence character varying,
    cin_number character varying,
    bank_name character varying,
    branch_name character varying,
    ac_holder_name character varying,
    ac_number character varying,
    ifsc_code character varying,
    upi_id character varying,
    terms_1 text,
    terms_2 text,
    terms_3 text,
    logo_url character varying,
    qr_url character varying
);


ALTER TABLE public.shop_settings OWNER TO postgres;

--
-- Name: shops; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.shops (
    id uuid NOT NULL,
    tenant_id uuid,
    name character varying NOT NULL,
    code character varying,
    address character varying NOT NULL,
    city character varying,
    contact_number character varying,
    status character varying,
    is_primary boolean,
    account_holder_name character varying,
    created_at timestamp without time zone
);


ALTER TABLE public.shops OWNER TO postgres;

--
-- Name: subscription_payments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.subscription_payments (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    subscription_id uuid NOT NULL,
    tenant_id uuid NOT NULL,
    amount numeric(10,2) NOT NULL,
    currency character varying(10) NOT NULL,
    payment_gateway character varying(50) NOT NULL,
    gateway_order_id character varying(100),
    gateway_payment_id character varying(100),
    status character varying(30) NOT NULL,
    payment_date timestamp without time zone NOT NULL,
    notes text
);


ALTER TABLE public.subscription_payments OWNER TO postgres;

--
-- Name: subscription_plans; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.subscription_plans (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    plan_code character varying(50) NOT NULL,
    name character varying(100) NOT NULL,
    description text,
    price numeric(10,2) NOT NULL,
    currency character varying(10) NOT NULL,
    billing_cycle character varying(20) NOT NULL,
    duration_days integer NOT NULL,
    features json NOT NULL,
    is_active boolean NOT NULL,
    is_popular boolean NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    gst_applicable boolean DEFAULT true NOT NULL,
    discount_pct numeric(5,2) DEFAULT 0.00 NOT NULL
);


ALTER TABLE public.subscription_plans OWNER TO postgres;

--
-- Name: tenant_subscriptions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.tenant_subscriptions (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tenant_id uuid NOT NULL,
    outlet_id uuid,
    plan_id uuid NOT NULL,
    status character varying(30) NOT NULL,
    price_paid numeric(10,2) NOT NULL,
    currency character varying(10) NOT NULL,
    started_at timestamp without time zone NOT NULL,
    expires_at timestamp without time zone NOT NULL,
    payment_method character varying(50),
    payment_reference character varying(100),
    invoice_number character varying(100),
    notes text,
    auto_renew boolean NOT NULL,
    purchased_by_id uuid,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


ALTER TABLE public.tenant_subscriptions OWNER TO postgres;

--
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    id uuid NOT NULL,
    tenant_id uuid,
    outlet_id uuid,
    role character varying NOT NULL,
    phone character varying NOT NULL,
    name character varying NOT NULL,
    email character varying,
    password character varying,
    avatar_url character varying,
    saved_addresses jsonb,
    is_active boolean,
    location character varying,
    created_at timestamp without time zone
);


ALTER TABLE public.users OWNER TO postgres;

--
-- Data for Name: alembic_version; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.alembic_version (version_num) FROM stdin;
b2d4f6h8j0l2
\.


--
-- Data for Name: distributors; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.distributors (id, tenant_id, shop_id, name, contact_person, phone, email, address, gstin, notes, is_active, created_at) FROM stdin;
\.


--
-- Data for Name: hardware_orders; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.hardware_orders (id, tenant_id, outlet_id, product_id, order_number, quantity, unit_price, total_price, contact_name, contact_phone, contact_email, shipping_address, city, state, pincode, status, payment_status, payment_method, payment_reference, tracking_number, courier_partner, notes, created_at, updated_at, plan_id, plan_name, plan_price, order_type, order_source) FROM stdin;
9c1411d9-62e3-47e1-8a07-62d8d9b9a2f4	9f3670ca-438f-4251-984c-8fc230826a1b	03ed5320-1245-4830-bfb8-686d44d399b0	\N	HWO-202611-0001	1	0.00	0.00	NAIYO24	6289171798	\N	1	KOLKATA	\N	700032	NEW	PENDING	UPI	\N	\N	\N	\N	2026-11-28 14:45:46.956401	2026-11-28 14:45:46.957402	PLAN-1-INFLUENCER	PLAN-1-INFLUENCER	0.00	SERVICE_PLAN	DASHBOARD
\.


--
-- Data for Name: hardware_products; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.hardware_products (id, sku, name, category, brand, model_number, short_description, description, specifications, features, price, mrp, discount_pct, tax_rate, primary_image_url, images, stock_quantity, in_stock, warranty_months, is_popular, is_featured, is_active, sort_order, created_at, updated_at, offer_price) FROM stdin;
76782238-a610-4b08-9000-e2460962b457	SB-CSH-DWR-RJ11	SirfBill Heavy-Duty Electronic Cash Drawer 	CASH_DRAWER	SirfBill	SB-CD410	Steel construction cash drawer with 5 Currency Bill compartments, 8 Coin cups, and 3-position security key lock.	Plugs directly into your thermal receipt printer via RJ11 telephone jack. Automatically pops open whenever a cash bill is settled from SirfBill POS.	{"lock": "3-Position Key Lock (Manual Open, Electric Auto-Trigger, Lock)", "trays": "5 Bill Compartments with metal wire clips + 8 Removable Coin Cups", "interface": "RJ11 / RJ12 6-pin connector (24V compatible with 80mm printers)", "dimensions": "410mm (W) x 420mm (D) x 100mm (H)", "durability": "1 Million+ open/close cycles", "construction": "Thick gauge cold-rolled steel with scratch-resistant powder coating"}	["Auto-pops open on cash invoice print; remains locked on digital/card payments", "Includes media slot on front bezel for inserting credit card slips and cheques without opening drawer", "Supplied with 2 physical brass security keys", "1 Year Replacement Warranty"]	2799.00	4200.00	33.36	18.00	https://m.media-amazon.com/images/W/BW_MEDIAX_AVIF_MEASUREMENT_1306696-T4/images/I/41lWKKaEjAL.jpg	["https://m.media-amazon.com/images/W/BW_MEDIAX_AVIF_MEASUREMENT_1306696-T4/images/I/41lWKKaEjAL.jpg"]	60	t	12	f	f	t	4	2026-11-21 08:33:53.377751	2026-11-21 08:33:53.377752	\N
4fb9381b-240f-4b2d-a7c0-f9e4e2524af5	SB-PPR-80MM-BOX50	SirfBill Premium 80mm Thermal Paper Rolls (Box of 50 Rolls)	PAPER_ROLLS	SirfBill	SB-P80-50	BPA-Free 80mm x 50-meter ultra-white high-density thermal paper rolls with 5-year image durability.	Specially formulated thermal coating protects your thermal printhead from abrasion and delivers jet-black text and sharp QR codes on every invoice.	{"coating": "BPA-Free, Dust-free, Moisture-proof inner foil wrap", "roll_width": "80mm (3-inch)", "roll_length": "50 meters per roll", "box_quantity": "50 Rolls per sealed carton", "paper_weight": "55 GSM high-grade woodfree thermal paper", "image_retention": "Up to 5 years under indoor storage"}	["Red end-of-roll warning stripe indicates when paper is running low", "Jam-free smooth winding prevents thermal printer gear slippage", "High thermal sensitivity yields dark black text with minimal printer energy", "Free doorstep delivery on carton box orders"]	1899.00	2500.00	24.04	12.00	https://m.media-amazon.com/images/I/61aR49VzihL._AC_UF1000,1000_QL80_.jpg	["https://m.media-amazon.com/images/I/61aR49VzihL._AC_UF1000,1000_QL80_.jpg"]	200	t	0	t	f	t	6	2026-11-21 08:33:53.377759	2026-11-21 08:33:53.37776	\N
775e2545-21be-4394-b6bf-d98f0da9b39c	SB-POS-156-DUAL	SirfBill All-in-One 15.6-inch Dual Screen Touch POS Terminal	POS_TERMINAL	SirfBill	SB-T15 Dual	Commercial True-Flat PCAP Touch Terminal with 15.6" Cashier Display + 10.1" Customer Facing Ad/QR Screen.	High-performance billing computer built for heavy continuous 24/7 restaurant operations. Quad-Core J4125 processor, 8GB DDR4 RAM, 128GB High-Speed SSD, and aluminum alloy die-cast stand.	{"os": "Windows 11 Pro 64-bit Pre-activated / SirfBill Desktop POS Pre-installed", "ram": "8 GB DDR4", "ports": ["6x USB", "1x LAN RJ45", "1x HDMI", "1x COM / RS232", "1x Audio Out"], "stand": "Heavy-duty Aluminum Alloy Die-Cast Stand (Anti-vibration)", "storage": "128 GB M.2 NVMe SSD", "processor": "Intel Celeron Quad-Core J4125 (up to 2.7 GHz)", "main_display": "15.6 inch Full HD (1920x1080) Projected Capacitive Touch", "secondary_display": "10.1 inch Customer Screen for dynamic UPI QR, Bill Review & Ads"}	["Customer-facing screen displays live cart itemization and Dynamic Bharat UPI QR", "Waterproof, dustproof, and grease-resistant front touch bezel (IP54 rated)", "Fanless silent cooling architecture prevents kitchen flour and oil dust ingress", "Includes pre-installed SirfBill Restaurant POS Suite", "1 Year On-site Manufacturer Warranty"]	28999.00	38000.00	23.69	18.00	https://sc04.alicdn.com/kf/H8d81e6d52054484ebc8d99d255b702f30.png	["https://sc04.alicdn.com/kf/H8d81e6d52054484ebc8d99d255b702f30.png"]	25	t	12	t	t	t	2	2026-11-21 08:33:53.377743	2026-11-21 08:33:53.377744	\N
a612bb60-785a-4f5c-afb7-9d8cbd633226	SB-PRN-80MM-PRO	SirfBill 80mm High-Speed Thermal Receipt & KOT Printer	PRINTER	SirfBill	SB-80T Pro	Triple Interface (USB + LAN + Bluetooth) thermal printer with 260mm/s print speed and heavy-duty auto cutter.	Engineered specifically for heavy restaurant kitchen grease environments and ultra-fast counter billing. Features drop-in paper loading, audible beep buzzer on KOT arrival, and direct RJ11 cash drawer trigger.	{"interfaces": ["USB 2.0", "Ethernet / LAN (RJ45)", "Bluetooth 4.2", "Cash Drawer (RJ11)"], "resolution": "203 DPI (8 dots/mm)", "command_set": "ESC / POS Compatible", "cutter_life": "1.5 Million cuts", "paper_width": "80mm (3.15 inch)", "print_speed": "260 mm/sec", "printhead_life": "150 KM", "os_compatibility": ["Android", "Windows 10/11", "iOS", "Linux", "macOS"]}	["Triple connectivity: Print simultaneously over LAN from multiple Waiter Tablets and USB POS", "Built-in automatic paper cutter (partial and full cut)", "Loud acoustic buzzer and LED warning for noisy kitchen environments", "Direct plug-and-play with SirfBill POS with zero driver configuration", "1 Year Full Brand Replacement Warranty with doorstep pickup"]	5499.00	7999.00	31.25	18.00	https://m.media-amazon.com/images/I/41x2o1jcUXL._AC_UF1000,1000_QL80_.jpg	["https://m.media-amazon.com/images/I/41x2o1jcUXL._AC_UF1000,1000_QL80_.jpg"]	85	t	12	t	t	t	1	2026-11-21 08:33:53.377731	2026-11-21 08:33:53.377737	\N
bd452653-a7ef-4308-9d66-b715083ad6fc	SB-PDA-WTR-55	SirfBill 5.5-inch Handheld Captain Tablet with Built-in 58mm Printer	HANDHELD_PDA	SirfBill	SB-PDA V2	Wireless Android 12 Captain Ordering Terminal with integrated 58mm high-speed receipt printer and 4G/WiFi.	Empower your captains and waiters to take orders table-side, select modifiers, trigger instant KOT printing, and accept UPI QR payments right at the guest's dining table.	{"os": "Android 12 with GMS Certification", "camera": "5.0 MP Rear Camera with Flash for quick QR / Barcode scanning", "screen": "5.5 inch HD IPS Touchscreen (1440x720)", "battery": "5000 mAh Li-Ion (12 Hours continuous shift operation)", "printer": "Integrated 58mm Thermal Printer (70 mm/sec speed)", "connectivity": ["Dual Band Wi-Fi 2.4G/5G", "4G LTE Dual SIM", "Bluetooth 5.0", "Type-C Fast Charge"]}	["Table-side ordering and instant bill printing from the waiter's pocket", "Ultra-long 5000mAh battery handles double lunch/dinner shifts without recharging", "Drop-tested to 1.5 meters onto concrete floor with rubberized bumper edges", "1 Year Brand Warranty"]	11499.00	16500.00	30.31	18.00	https://m.media-amazon.com/images/I/41e++vJmeNL._AC_UF350,350_QL50_.jpg	["https://m.media-amazon.com/images/I/41e++vJmeNL._AC_UF350,350_QL50_.jpg"]	40	t	12	t	t	t	3	2026-11-21 08:33:53.377747	2026-11-21 08:33:53.377748	\N
f41f9df4-f5b7-4e48-9d93-f75d3feff477	HW-TEST-D33500	SirfBill Kitchen Display Screen 21.5-inch Industrial	KDS_DISPLAY	SirfBill	SB-KDS21	Waterproof stainless steel KDS screen for hot kitchen steam environments.	Full HD 1080p display with anti-glare tempered glass, loud audio alert buzzer, and VESA mount.	{"ip_rating": "IP65 Waterproof front", "resolution": "1920x1080", "screen_size": "21.5 inch"}	["Steam & Grease resistant", "VESA 100x100 wall mount included", "Supports KOT bump bar"]	13999.00	19999.00	30.00	18.00	https://www.poscentral.in/images/thumbnails/360/360/detailed/42/KDS_with_Bar_Facing_left__25A06KIOuS.png	["https://www.poscentral.in/images/thumbnails/360/360/detailed/42/KDS_with_Bar_Facing_left__25A06KIOuS.png"]	35	t	24	f	t	t	0	2026-11-21 12:05:43.332413	2026-11-21 12:05:43.339294	\N
\.


--
-- Data for Name: restaurant_audit_events; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.restaurant_audit_events (id, outlet_id, tenant_id, actor_id, action, entity_name, entity_id, reason, before_state, after_state, created_at) FROM stdin;
c3b5cb98-7505-4a02-88e3-25ad9786be98	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	c7798e71-81d1-4c7f-8c57-b6d62ad98c9c	\N	{"status": "COMPLETED"}	{"status": "SENT_TO_KITCHEN"}	2026-11-21 10:29:20.856485
9760b837-5587-4667-88b8-68862b7f9246	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	c7798e71-81d1-4c7f-8c57-b6d62ad98c9c	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-21 10:29:22.261239
407ba0a9-b22a-4073-bd72-c68585ef920c	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	c7798e71-81d1-4c7f-8c57-b6d62ad98c9c	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-21 10:29:23.006109
258bfce2-93cd-49ea-aa9a-c4b237623f1e	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	a12c1241-06c0-4a27-8e34-fbd76766cec2	\N	{"status": "COMPLETED"}	{"status": "SENT_TO_KITCHEN"}	2026-11-21 10:31:59.523725
d66ab973-0a5b-4a45-9d6d-d4664f01118f	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	a12c1241-06c0-4a27-8e34-fbd76766cec2	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-21 10:32:00.022792
faea541b-4b48-4b58-aba9-22b6ed3f78fd	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	9ee122f7-4168-4b5b-96a1-d074bfcf8b63	\N	{"status": "COMPLETED"}	{"status": "SENT_TO_KITCHEN"}	2026-11-21 10:32:00.719014
3b7b7e8f-26d6-472e-a926-7d71251d911b	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	9ee122f7-4168-4b5b-96a1-d074bfcf8b63	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-21 10:32:00.921558
e88a3c0b-f5aa-4dee-9c19-fecbf36aa5eb	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	a12c1241-06c0-4a27-8e34-fbd76766cec2	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-21 10:32:01.59266
4628ae55-9842-4cbb-99c9-1db4908902b9	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	9ee122f7-4168-4b5b-96a1-d074bfcf8b63	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-21 10:32:02.544808
c5b6f1d1-ee99-40cd-9885-7c9424757193	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	3bfcd589-a138-4535-a47d-0e2ba4df7c08	\N	{"status": "COMPLETED"}	{"status": "SENT_TO_KITCHEN"}	2026-11-21 10:33:30.736387
8b79682c-39b5-405e-8c0b-aa33619365e7	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	3bfcd589-a138-4535-a47d-0e2ba4df7c08	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-21 10:33:31.544917
a46a8050-802a-43ef-8f26-e12a242ecc86	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	3bfcd589-a138-4535-a47d-0e2ba4df7c08	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-21 10:33:32.089287
0634bfc5-2825-4414-872d-23b3585764b4	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	3bfcd589-a138-4535-a47d-0e2ba4df7c08	\N	{"status": "COMPLETED"}	{"status": "SENT_TO_KITCHEN"}	2026-11-21 10:33:57.633737
4081cef9-321d-4241-8ec8-e7e3eb066823	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	3bfcd589-a138-4535-a47d-0e2ba4df7c08	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-21 10:33:57.882527
cb5dea7a-8f5f-4f69-861c-b0e16ee9c9ef	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	3bfcd589-a138-4535-a47d-0e2ba4df7c08	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-21 10:33:58.205408
8afe126e-5ec2-4cac-b276-a91d30509860	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	b6afb0b8-7814-405d-be8d-2c523bce6540	USER_LOGOUT	user	b6afb0b8-7814-405d-be8d-2c523bce6540	Logged out from ADMIN panel (IP: 172.22.0.1)	\N	\N	2026-11-23 09:45:07.868135
533c2606-a64c-4161-9f79-1c4ae5ef2ca7	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	b6afb0b8-7814-405d-be8d-2c523bce6540	USER_LOGOUT	user	b6afb0b8-7814-405d-be8d-2c523bce6540	Logged out from POS panel (IP: 172.22.0.1)	\N	\N	2026-11-23 09:45:07.963009
ab266985-c0ed-4e01-b9b4-ad4ac07983f1	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	\N	USER_LOGOUT	user	session	Logged out from KITCHEN panel (IP: 172.22.0.1)	\N	\N	2026-11-23 09:48:34.234353
100ae927-65b7-445f-8c3d-4f55bd86a652	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	295040ce-240b-47d4-bca1-4927c3b23cb3	\N	{"status": "COMPLETED"}	{"status": "READY"}	2026-11-23 10:51:52.565246
85098174-0b7d-487a-80b2-15447755dfc8	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	295040ce-240b-47d4-bca1-4927c3b23cb3	\N	{"status": "READY"}	{"status": "SENT_TO_KITCHEN"}	2026-11-23 10:51:52.664993
7bd261a6-9c8b-4215-80ed-d28e44370462	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	295040ce-240b-47d4-bca1-4927c3b23cb3	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-23 10:51:52.859643
158c4604-d501-49c9-84a6-53d6818633c0	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	2610c5a1-db11-46f9-83ae-c733adb06a4f	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SENT_TO_KITCHEN"}	2026-11-27 03:37:50.042516
de3985cd-df06-4fbe-bed8-72af489aa166	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	2610c5a1-db11-46f9-83ae-c733adb06a4f	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-27 03:37:50.125638
3b709d42-a8eb-4b18-a322-ade04ddde366	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	2610c5a1-db11-46f9-83ae-c733adb06a4f	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-27 03:37:51.158319
d9f15277-8b08-4586-b58c-4b8b51c81a94	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	57fb6df4-de6a-4cd1-bf02-1ba0d4a2cbe0	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SENT_TO_KITCHEN"}	2026-11-27 03:37:51.804439
e37601cf-41a5-4e29-908f-e9f7a288b676	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	57fb6df4-de6a-4cd1-bf02-1ba0d4a2cbe0	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-27 03:37:51.946096
e4fd9076-a107-4f25-87a6-b890f38db039	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	57fb6df4-de6a-4cd1-bf02-1ba0d4a2cbe0	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-27 03:37:52.111677
1b31d837-bb67-4613-902c-82c326591e0e	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	0a560353-8042-4294-8019-cb64f9218ef6	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SENT_TO_KITCHEN"}	2026-11-27 03:55:21.776475
8c14385f-997c-4945-9186-15baa137bb55	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	57fb6df4-de6a-4cd1-bf02-1ba0d4a2cbe0	\N	{"status": "COMPLETED"}	{"status": "SENT_TO_KITCHEN"}	2026-11-27 03:55:22.711387
fde67f8b-33eb-4afa-bb4c-f70f07a6d523	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	57fb6df4-de6a-4cd1-bf02-1ba0d4a2cbe0	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-27 03:55:23.604986
12f3ac5c-1571-4db4-9eab-8286853c66e4	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	0a560353-8042-4294-8019-cb64f9218ef6	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-27 03:55:29.462835
e47d1ef1-e650-419b-a949-280107495fef	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	0a560353-8042-4294-8019-cb64f9218ef6	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-27 03:55:30.556969
5f537f25-fea1-4b79-b1a7-bc41def63419	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	57fb6df4-de6a-4cd1-bf02-1ba0d4a2cbe0	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-27 03:55:31.577987
3572026a-c3ba-4f0e-a027-c0e7f8007246	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	0a560353-8042-4294-8019-cb64f9218ef6	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SENT_TO_KITCHEN"}	2026-11-27 03:56:30.447349
794d6a9e-d344-4ef5-93f0-3800b70ab080	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	0a560353-8042-4294-8019-cb64f9218ef6	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-27 03:56:31.323796
d5638d4d-7d9a-4f6e-9642-7f20ebfe4d48	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	0a560353-8042-4294-8019-cb64f9218ef6	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-27 03:56:31.750481
42fb854b-38a0-43f5-a5ee-5144c638bfcd	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	550d85f8-6c01-4318-a464-d9f536123748	\N	{"status": "COMPLETED"}	{"status": "READY"}	2026-11-27 07:12:31.195109
a0c31fc6-d73b-4a20-9484-0e1f44b7af16	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	550d85f8-6c01-4318-a464-d9f536123748	\N	{"status": "READY"}	{"status": "SENT_TO_KITCHEN"}	2026-11-27 07:12:31.225583
a6dfd842-1f47-4207-901c-831f76739599	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	550d85f8-6c01-4318-a464-d9f536123748	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SERVED"}	2026-11-27 07:12:31.302964
a0a201c9-9520-42ed-ac2d-2f26e44c9005	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	0a560353-8042-4294-8019-cb64f9218ef6	\N	{"status": "COMPLETED"}	{"status": "SENT_TO_KITCHEN"}	2026-11-27 07:12:31.430917
be748fd5-cdd0-4c7d-8d92-88c64bdb2902	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	0a560353-8042-4294-8019-cb64f9218ef6	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-27 07:12:31.520186
5f0fb8be-9958-4ca7-b3d0-04af1c1715a6	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	0a560353-8042-4294-8019-cb64f9218ef6	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SERVED"}	2026-11-27 07:12:31.518533
5fa5c8ce-e95c-40d8-8bb6-e3b7f02f0d93	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	57fb6df4-de6a-4cd1-bf02-1ba0d4a2cbe0	\N	{"status": "COMPLETED"}	{"status": "SENT_TO_KITCHEN"}	2026-11-27 07:12:31.895798
c049e4c3-165d-4f6a-80b1-a3dbee5aefed	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	57fb6df4-de6a-4cd1-bf02-1ba0d4a2cbe0	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-27 07:12:32.941295
b963b951-8461-42ce-816b-4550979a4a79	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	594e218d-a4d0-4eb6-9261-3454824a1cd8	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SENT_TO_KITCHEN"}	2026-11-27 07:12:39.007727
a2be787d-cf45-4e62-82fa-f0ddf87a48ba	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	594e218d-a4d0-4eb6-9261-3454824a1cd8	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-27 07:12:40.558501
c37b64a9-4b7a-4d13-9f3f-130c73b2ce7a	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	594e218d-a4d0-4eb6-9261-3454824a1cd8	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SENT_TO_KITCHEN"}	2026-11-27 07:13:45.271578
ce92fa81-d543-441f-993d-73b7c9cb0f74	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	594e218d-a4d0-4eb6-9261-3454824a1cd8	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-27 07:13:46.724394
8542416b-db17-4779-a383-efa91996af56	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	57fb6df4-de6a-4cd1-bf02-1ba0d4a2cbe0	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-27 07:12:32.393085
1fe88707-82c5-4070-9986-7f47389f7b55	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	594e218d-a4d0-4eb6-9261-3454824a1cd8	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-27 07:13:47.008935
ce5486c2-38fb-4752-87a4-deb0cb37db2f	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	2bb2f513-8cc5-4b13-b6d7-9a58e5c3f629	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SENT_TO_KITCHEN"}	2026-11-27 07:26:13.038476
3456b41c-3593-43ee-8962-6aca9d9d3195	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	594e218d-a4d0-4eb6-9261-3454824a1cd8	\N	{"status": "COMPLETED"}	{"status": "SENT_TO_KITCHEN"}	2026-11-27 07:26:14.335542
a278df03-ea82-4d4f-ad9f-78228dd5ed6c	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	594e218d-a4d0-4eb6-9261-3454824a1cd8	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-27 07:26:15.195538
01ffe665-244d-4848-bfd7-04b20cefd43d	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	594e218d-a4d0-4eb6-9261-3454824a1cd8	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-27 07:26:15.26077
244f042c-0a4d-4684-99f1-898d4a74ea0c	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	550d85f8-6c01-4318-a464-d9f536123748	\N	{"status": "COMPLETED"}	{"status": "SENT_TO_KITCHEN"}	2026-11-27 07:26:15.592105
079cba2a-e755-4e6e-84cf-5661b3f4ee02	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	550d85f8-6c01-4318-a464-d9f536123748	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-27 07:26:16.030247
64ab1b47-de30-4c65-91fe-da684a1b48ad	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	550d85f8-6c01-4318-a464-d9f536123748	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-27 07:26:16.51683
3bca7a5c-5070-498b-add8-d8317db64e57	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	0a560353-8042-4294-8019-cb64f9218ef6	\N	{"status": "COMPLETED"}	{"status": "SENT_TO_KITCHEN"}	2026-11-27 07:26:16.769743
f65a6fb2-5939-4a6b-93ef-60595c782895	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	0a560353-8042-4294-8019-cb64f9218ef6	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-27 07:26:17.136567
bd8cc8fc-0d4e-4eb3-a8f3-bb8972f8f7ce	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	0a560353-8042-4294-8019-cb64f9218ef6	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-27 07:26:17.985991
fcc7f317-f553-4bf3-8b0c-d5949e803fba	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	2bb2f513-8cc5-4b13-b6d7-9a58e5c3f629	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-27 07:26:20.497748
2c747380-5aa5-4602-8411-5575fd32ff20	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	2bb2f513-8cc5-4b13-b6d7-9a58e5c3f629	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-27 07:26:22.136662
ffceb39f-49af-450a-9edc-a7e077db0fd4	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	0bfe058a-bc56-4fc5-b217-760ef8308187	ORDER_CANCELLED	order	550d85f8-6c01-4318-a464-d9f536123748	\N	{"status": "SERVED"}	{"status": "CANCELLED"}	2026-11-27 07:26:38.748261
4a789b70-0a01-4131-946b-19f50b05d9d3	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	0bfe058a-bc56-4fc5-b217-760ef8308187	ORDER_CANCELLED	order	594e218d-a4d0-4eb6-9261-3454824a1cd8	\N	{"status": "SERVED"}	{"status": "CANCELLED"}	2026-11-27 07:26:49.742489
5ec90427-ccfb-459b-a04b-89a09cfaf52b	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	2bb2f513-8cc5-4b13-b6d7-9a58e5c3f629	\N	{"status": "COMPLETED"}	{"status": "SENT_TO_KITCHEN"}	2026-11-27 07:31:23.083726
a148f1f9-5ae2-4bcc-9611-41e20090bec8	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	2bb2f513-8cc5-4b13-b6d7-9a58e5c3f629	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-27 07:31:23.31448
5b875301-1528-4f9f-a808-ca1c9554f6ec	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	2bb2f513-8cc5-4b13-b6d7-9a58e5c3f629	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-27 07:31:23.438036
f9063441-4c25-4157-b175-7e97b19f2cd2	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	0321a4dc-df48-4d7f-a156-7815d987f87e	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SENT_TO_KITCHEN"}	2026-11-27 07:31:24.053705
aee07c4e-3b0f-4bcc-8d95-58820a96c25c	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	0321a4dc-df48-4d7f-a156-7815d987f87e	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-27 07:31:24.790056
bf3ae5c2-0597-435c-80b1-ae465346d306	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	0321a4dc-df48-4d7f-a156-7815d987f87e	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-27 07:31:25.250682
820141cc-fc01-4d03-8c60-6381859ee06b	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	0bfe058a-bc56-4fc5-b217-760ef8308187	ORDER_CANCELLED	order	2bb2f513-8cc5-4b13-b6d7-9a58e5c3f629	\N	{"status": "SERVED"}	{"status": "CANCELLED"}	2026-11-27 07:32:40.320863
09c80c5d-1c15-45c6-b15c-1a4eeb649114	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	0321a4dc-df48-4d7f-a156-7815d987f87e	\N	{"status": "COMPLETED"}	{"status": "SENT_TO_KITCHEN"}	2026-11-27 07:38:53.494706
53a90108-01e8-46dd-9e86-4c1df1a55973	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	0321a4dc-df48-4d7f-a156-7815d987f87e	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-27 07:38:54.132156
a6cf7da2-8963-4950-8e2d-5d567f6b2e6c	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	0321a4dc-df48-4d7f-a156-7815d987f87e	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-27 07:38:54.269483
149dcbfc-250f-4876-bf3b-87372722ba14	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	6063d6d4-11ba-4fea-b0ad-682888dd5fac	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SENT_TO_KITCHEN"}	2026-11-27 07:38:56.768481
196f2108-366a-484d-a57c-d07c2bc91193	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	6063d6d4-11ba-4fea-b0ad-682888dd5fac	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-27 07:38:56.955582
f446848a-87f3-4936-9a65-f6485b104d20	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	6063d6d4-11ba-4fea-b0ad-682888dd5fac	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-27 07:38:57.482268
26724f8b-2844-4bfd-89d5-864234c50eda	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	0bfe058a-bc56-4fc5-b217-760ef8308187	ORDER_CANCELLED	order	0321a4dc-df48-4d7f-a156-7815d987f87e	\N	{"status": "SERVED"}	{"status": "CANCELLED"}	2026-11-27 07:39:11.40415
e113800f-4112-4d27-bcc5-b42d4bad0538	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	6063d6d4-11ba-4fea-b0ad-682888dd5fac	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SENT_TO_KITCHEN"}	2026-11-27 07:39:47.934913
d40b0379-da86-4e7c-ae26-6aca7daa5932	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	6063d6d4-11ba-4fea-b0ad-682888dd5fac	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-27 07:39:48.533951
cf0de467-db6e-4296-b20a-98f9a243b3e3	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	6063d6d4-11ba-4fea-b0ad-682888dd5fac	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-27 07:39:48.644262
c3016f67-3040-49fe-b13d-5c44877f2541	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	6063d6d4-11ba-4fea-b0ad-682888dd5fac	\N	{"status": "COMPLETED"}	{"status": "SENT_TO_KITCHEN"}	2026-11-27 08:06:04.930795
068e8d43-6708-4a5a-b781-bb27267ba680	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	6063d6d4-11ba-4fea-b0ad-682888dd5fac	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-27 08:06:05.07502
40531dc9-5c86-4c9c-a92a-6b11496cdf5e	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	6063d6d4-11ba-4fea-b0ad-682888dd5fac	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-27 08:06:05.956971
b05c252f-fdbf-4729-abde-d9bc39aa1ff8	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	351421c4-d391-47ea-bc56-46de73e14279	\N	{"status": "COMPLETED"}	{"status": "SENT_TO_KITCHEN"}	2026-11-27 08:06:07.137613
3fff71a2-baee-4c0f-93a3-828db84d4881	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	351421c4-d391-47ea-bc56-46de73e14279	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-27 08:06:07.330572
e6427bcf-09df-4897-929a-687b50db9941	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	1553c52c-5d54-47f5-a57b-73e403ed102d	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-27 08:06:10.384545
6f068a2e-c7eb-4fe0-8d37-07b888ac123a	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	351421c4-d391-47ea-bc56-46de73e14279	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SERVED"}	2026-11-27 08:06:07.491446
7e51227d-df82-4985-95f1-a2324202219c	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	1553c52c-5d54-47f5-a57b-73e403ed102d	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SENT_TO_KITCHEN"}	2026-11-27 08:06:09.686401
74a84ac6-208c-47ec-a965-1111d585c503	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	1553c52c-5d54-47f5-a57b-73e403ed102d	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-27 08:06:09.820851
40fce3e7-e583-4db6-be7c-dfcb4c0c0712	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	1553c52c-5d54-47f5-a57b-73e403ed102d	\N	{"status": "COMPLETED"}	{"status": "SENT_TO_KITCHEN"}	2026-11-27 08:12:41.577891
4b5ae7e2-38ed-416e-a4f3-c0b12ddb0f48	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	1553c52c-5d54-47f5-a57b-73e403ed102d	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SERVED"}	2026-11-27 08:12:41.769999
fab27894-1f37-424e-8713-889c32f48c6e	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	1553c52c-5d54-47f5-a57b-73e403ed102d	\N	{"status": "SERVED"}	{"status": "READY"}	2026-11-27 08:12:41.853378
0fb5f69d-a078-4f16-871f-a0e4a3f6630a	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	351421c4-d391-47ea-bc56-46de73e14279	\N	{"status": "COMPLETED"}	{"status": "SENT_TO_KITCHEN"}	2026-11-27 08:12:41.926372
42fd9ee8-f9e6-409a-b34d-7d0c9bcd602a	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	351421c4-d391-47ea-bc56-46de73e14279	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-27 08:12:42.186888
147f46f2-24fe-4baf-94e6-1ddf705eab16	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	351421c4-d391-47ea-bc56-46de73e14279	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SERVED"}	2026-11-27 08:12:42.459655
bf31cfd5-5adb-44a7-a7de-9abea046e4a8	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	b61f6382-5790-40c8-93b0-1dfea7e70878	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SENT_TO_KITCHEN"}	2026-11-27 08:12:44.645984
d1e437bd-5854-44c2-a66f-fd6a479a4bf9	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	b61f6382-5790-40c8-93b0-1dfea7e70878	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-27 08:12:44.949843
ed107b54-4adf-4483-83ac-ad1cb056214e	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	b61f6382-5790-40c8-93b0-1dfea7e70878	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-27 08:12:45.562455
8489d10f-d902-497c-8b6f-9cdd5c423b02	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	0bfe058a-bc56-4fc5-b217-760ef8308187	ORDER_CANCELLED	order	351421c4-d391-47ea-bc56-46de73e14279	\N	{"status": "SERVED"}	{"status": "CANCELLED"}	2026-11-27 08:13:32.998623
589b4b58-e93e-4250-b1d9-bbf77a63289a	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	b61f6382-5790-40c8-93b0-1dfea7e70878	\N	{"status": "COMPLETED"}	{"status": "SENT_TO_KITCHEN"}	2026-11-27 08:23:23.117452
6c7d9dba-a528-4b5a-906a-ae7c5b86ec8a	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	b61f6382-5790-40c8-93b0-1dfea7e70878	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-27 08:23:23.653721
bedfea9a-7e39-42b5-ad34-4d037b7406c4	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	b61f6382-5790-40c8-93b0-1dfea7e70878	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-27 08:23:24.295192
6d7a67d6-a202-498d-953a-0f88c1d90b41	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	7965d622-f6b1-4069-901f-1170e118f001	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SENT_TO_KITCHEN"}	2026-11-27 08:23:25.108961
190e3e1b-401c-4fc9-9834-43479597429e	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	7965d622-f6b1-4069-901f-1170e118f001	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-27 08:23:25.990766
a9412d91-580e-412f-afb1-541349c8d583	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	7965d622-f6b1-4069-901f-1170e118f001	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-27 08:23:26.863901
ad62c020-b69d-4302-9e65-5104e92daa08	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	b61f6382-5790-40c8-93b0-1dfea7e70878	\N	{"status": "COMPLETED"}	{"status": "SENT_TO_KITCHEN"}	2026-11-27 08:35:43.631047
aeef45cd-d14e-412f-9811-9a379efaa25a	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	b61f6382-5790-40c8-93b0-1dfea7e70878	\N	{"status": "COMPLETED"}	{"status": "SERVED"}	2026-11-27 08:35:43.686943
b1c96c12-c3d2-4c90-9738-c02550a187ef	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	b61f6382-5790-40c8-93b0-1dfea7e70878	\N	{"status": "COMPLETED"}	{"status": "READY"}	2026-11-27 08:35:43.695027
b66dc625-2825-4a01-a709-8770b079f444	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	0003493f-b4dc-4608-b08f-bd12141d87c0	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SENT_TO_KITCHEN"}	2026-11-27 08:35:44.999348
aab0d95a-708b-417c-9d65-8847ce63efa3	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	0003493f-b4dc-4608-b08f-bd12141d87c0	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-27 08:35:45.437572
e5b6d44a-6776-453d-9b39-9b3bc8bee12b	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	0003493f-b4dc-4608-b08f-bd12141d87c0	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SERVED"}	2026-11-27 08:35:45.478855
9ee820d5-0ebe-4567-9a53-850af76c6f21	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	fb39d9a2-4b31-47af-beef-21c6a51f4493	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SENT_TO_KITCHEN"}	2026-11-27 11:05:09.036545
727e9a7b-8cb7-4ad5-a27c-ba2059fd903b	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	fb39d9a2-4b31-47af-beef-21c6a51f4493	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-27 11:05:31.300124
b4d9d35e-0348-4780-aa24-77faa47b12a5	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	862bce4a-f055-4657-a1de-fbfc49f65da4	ORDER_SERVED	order	fb39d9a2-4b31-47af-beef-21c6a51f4493	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-27 11:05:37.779266
d56ca9c5-d87a-41f2-8368-446231465f32	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	20c2bd77-325a-4e3b-879f-3d7152b840f7	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SENT_TO_KITCHEN"}	2026-11-27 11:06:54.600246
cec37191-b8a6-4d79-b3a5-410b93111d34	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	20c2bd77-325a-4e3b-879f-3d7152b840f7	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-27 11:06:57.562356
d46ef5d1-15ff-443e-a356-699ed7eaab1c	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	862bce4a-f055-4657-a1de-fbfc49f65da4	ORDER_SERVED	order	20c2bd77-325a-4e3b-879f-3d7152b840f7	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-27 11:07:01.817636
4a84cbde-83f7-482e-8e19-6f3e03251a66	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	48a9e262-2682-415c-97db-f474fd09c535	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SENT_TO_KITCHEN"}	2026-11-27 11:09:03.895133
1d9cbf0d-6ee5-4b73-a9df-b2677364d77a	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	a0c4ee5c-a119-48f1-97d4-44fb4d9cd135	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SENT_TO_KITCHEN"}	2026-11-27 11:09:15.473371
4d3ca928-3ca5-4398-b436-866efefa39ba	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	a0c4ee5c-a119-48f1-97d4-44fb4d9cd135	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-27 11:09:27.133345
0b78b4fd-0148-40ec-a9b1-af4a015e6b59	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	862bce4a-f055-4657-a1de-fbfc49f65da4	ORDER_SERVED	order	a0c4ee5c-a119-48f1-97d4-44fb4d9cd135	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-27 11:09:39.621762
b9755696-b7cf-440e-8af8-483c1811a821	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	48a9e262-2682-415c-97db-f474fd09c535	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-27 11:09:44.332612
313c5f00-1477-43c9-bcff-594b8f7701b2	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	862bce4a-f055-4657-a1de-fbfc49f65da4	ORDER_SERVED	order	48a9e262-2682-415c-97db-f474fd09c535	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-27 11:09:49.72811
c52ad57e-ca2e-46b4-a489-dc79f2587cd9	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	af28548b-62a7-4425-baac-58900fb31e31	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SENT_TO_KITCHEN"}	2026-11-28 10:36:17.905899
3fcda2b1-4694-4c2c-8c55-c27c80e8262d	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	826c27b5-279a-4f12-a0a0-b3b1b2a73171	\N	{"status": "PENDING_CONFIRMATION"}	{"status": "SENT_TO_KITCHEN"}	2026-11-28 10:36:26.185227
6d20045d-a252-4ba0-8548-7cd0174319e6	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	63615701-9b21-4342-9e6b-88697e0c6f5d	\N	{"status": "PENDING_CONFIRMATION"}	{"status": "SENT_TO_KITCHEN"}	2026-11-28 10:36:39.195156
b29f674a-0487-433c-a30e-919fd0c779a7	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	af28548b-62a7-4425-baac-58900fb31e31	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-28 10:36:46.565093
09d31db1-c17d-4dfa-8ed9-20b393ccf1f2	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	862bce4a-f055-4657-a1de-fbfc49f65da4	ORDER_SERVED	order	af28548b-62a7-4425-baac-58900fb31e31	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-28 10:36:59.482949
9e2a889a-9208-413f-aa0e-cfd54d8d3ee5	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	63615701-9b21-4342-9e6b-88697e0c6f5d	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-28 10:37:07.625967
bbe417f9-2ae9-48f4-8b35-613f7498716c	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	862bce4a-f055-4657-a1de-fbfc49f65da4	ORDER_SERVED	order	63615701-9b21-4342-9e6b-88697e0c6f5d	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-28 10:37:24.949592
271d118f-3730-48f7-921f-3fe2f008094b	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	61ec0c79-a657-4279-a63a-bc7566b58a36	\N	{"status": "PENDING_CONFIRMATION"}	{"status": "SENT_TO_KITCHEN"}	2026-11-28 10:37:42.601031
14173573-42a4-4aa6-9f4b-43ea562dc274	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	826c27b5-279a-4f12-a0a0-b3b1b2a73171	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-28 10:38:15.320334
cf62a32d-a912-414e-8398-4303c3b9f405	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	862bce4a-f055-4657-a1de-fbfc49f65da4	ORDER_SERVED	order	826c27b5-279a-4f12-a0a0-b3b1b2a73171	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-28 10:38:25.163042
b886d79c-d4d2-4956-9b79-af533787f1c4	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	7168d1c3-f476-40c1-b9e1-0a26036b585e	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-28 10:39:56.22179
b78a56a9-fa17-4f8b-b92b-99c081ed5ba6	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	61ec0c79-a657-4279-a63a-bc7566b58a36	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-28 10:39:58.802964
6ff6ab4c-3582-4eeb-b5be-e7ada7bf9d86	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	862bce4a-f055-4657-a1de-fbfc49f65da4	ORDER_SERVED	order	7168d1c3-f476-40c1-b9e1-0a26036b585e	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-28 10:40:02.665656
cfbb7a7e-7240-47f7-9d6f-a0bc71c491bb	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	862bce4a-f055-4657-a1de-fbfc49f65da4	ORDER_SERVED	order	61ec0c79-a657-4279-a63a-bc7566b58a36	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-28 10:40:06.077708
df18faad-8f8a-4ec8-b5ba-889da1947c65	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	f9738202-6ca8-4b10-8980-4be5a497d8b7	\N	{"status": "PENDING_CONFIRMATION"}	{"status": "SENT_TO_KITCHEN"}	2026-11-28 11:42:56.819404
cbb0d90f-626a-4880-a322-26ac681f5c5b	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	f9738202-6ca8-4b10-8980-4be5a497d8b7	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-28 11:43:01.703486
b8f05d2a-3ef5-49df-ba20-1ed73a7a978c	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	f9738202-6ca8-4b10-8980-4be5a497d8b7	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-28 11:43:02.165263
667ccb95-89d3-4260-88c6-5aa83f40df17	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	23c95f57-bd1e-4fd1-b002-e5a15a8c2998	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SENT_TO_KITCHEN"}	2026-11-28 11:43:51.946391
ac85eb0a-944f-4787-b6a5-a97e7bc6a43c	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	23c95f57-bd1e-4fd1-b002-e5a15a8c2998	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-28 11:43:53.060573
9f0dae2a-2225-4ef9-8fc4-a04b0f39ad35	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	23c95f57-bd1e-4fd1-b002-e5a15a8c2998	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-28 11:43:56.459274
bfe6dd91-d03c-457a-a7bc-67bb92a9bdc6	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	b064153c-d8f5-495f-9857-4c9d1f0e6912	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SENT_TO_KITCHEN"}	2026-11-28 11:45:11.948504
219a4aa2-cdb7-4791-b7b5-96efc1107954	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	b064153c-d8f5-495f-9857-4c9d1f0e6912	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-28 11:45:15.942327
2e72fc06-286d-44b7-8c8b-98c04b21c5e4	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	b064153c-d8f5-495f-9857-4c9d1f0e6912	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-28 11:45:17.634202
363643ef-4b74-4fd0-b4cc-772525f5be1e	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	9788c529-8648-4cbb-931e-5e63db0e58c6	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-30 06:38:21.203563
bbfbfcd7-7fbb-49ba-9af2-a5d18d40dce3	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	9788c529-8648-4cbb-931e-5e63db0e58c6	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-30 08:10:48.965696
98bd5c1a-99a6-4704-9559-719d64de372a	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	9788c529-8648-4cbb-931e-5e63db0e58c6	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-30 08:10:49.39409
f2c82ff9-ee3b-4dd8-b633-994e38e10faf	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	0bfe058a-bc56-4fc5-b217-760ef8308187	ORDER_CANCELLED	order	8431ebde-25bd-44a5-b8dd-ed20623832b1	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "CANCELLED"}	2026-11-30 08:16:39.583239
16151188-ffcd-4376-91ae-3a40aed68534	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	0bfe058a-bc56-4fc5-b217-760ef8308187	ORDER_CANCELLED	order	b6096d59-604f-43e5-96a5-3170cffe030e	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "CANCELLED"}	2026-11-30 08:17:03.850743
b5caccdc-72a4-4f82-95b4-d728663d741f	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	9788c529-8648-4cbb-931e-5e63db0e58c6	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-30 08:27:50.577163
bb2e19e6-ad9a-4cbb-bf70-c0a0f3c5ceb6	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	bb06300b-4028-4d5c-9b7b-a780045eeb69	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SENT_TO_KITCHEN"}	2026-11-30 08:27:51.521972
512893a3-224c-4c52-a51a-9b2392e52c50	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	bb06300b-4028-4d5c-9b7b-a780045eeb69	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-30 08:27:51.711405
0a6993ad-0673-434c-b3ef-22d98353b266	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	bb06300b-4028-4d5c-9b7b-a780045eeb69	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-30 08:27:51.993846
9542c8e5-8611-43f2-90f8-e7fb1d75ad12	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	0bfe058a-bc56-4fc5-b217-760ef8308187	ORDER_CANCELLED	order	9788c529-8648-4cbb-931e-5e63db0e58c6	\N	{"status": "SERVED"}	{"status": "CANCELLED"}	2026-11-30 08:28:09.554675
bd725d10-c423-40bd-a4da-6017cf575e8c	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	a80b4719-f369-402a-934b-23cc29955399	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SENT_TO_KITCHEN"}	2026-11-30 09:26:43.023221
13429633-3169-4aff-a784-c8a0c2dfc53a	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	a80b4719-f369-402a-934b-23cc29955399	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-30 09:26:44.259042
8026b9ee-3cd0-400d-bf52-955fe40336a4	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	a80b4719-f369-402a-934b-23cc29955399	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-30 09:26:44.365656
7e709a6d-5332-4889-9cb2-cd0047fbd892	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	8b52a374-fa73-4833-953e-a927f5e7a59e	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SENT_TO_KITCHEN"}	2026-11-30 09:26:45.264598
327e9b85-acf6-49c8-856a-b78d7145fc2d	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	8b52a374-fa73-4833-953e-a927f5e7a59e	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-30 09:26:45.42496
1d352614-03dc-434a-9d9e-33d3a7e24ce6	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	8b52a374-fa73-4833-953e-a927f5e7a59e	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-30 09:26:46.266973
0546a9d6-d891-4ae0-814e-bd8286373f9c	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	0bfe058a-bc56-4fc5-b217-760ef8308187	ORDER_CANCELLED	order	8b9ac5d1-e6d4-4ae6-a8d9-342c16157a67	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "CANCELLED"}	2026-11-30 12:16:11.366839
790a847d-aa8b-4b34-b144-c1c629ff31d1	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	b81cc4ef-5fc8-4eb4-af1a-1c59408dbd54	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SENT_TO_KITCHEN"}	2026-11-30 13:17:31.369975
7546cca4-90b2-4d1a-85dc-c94e2dc3bc62	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	b81cc4ef-5fc8-4eb4-af1a-1c59408dbd54	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-30 13:17:31.417754
dd13c049-8e33-4158-bcb9-e1329dc687a5	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	b81cc4ef-5fc8-4eb4-af1a-1c59408dbd54	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-30 13:17:32.082055
aa594c86-4a0e-49ee-a03d-5ee246238932	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	b81cc4ef-5fc8-4eb4-af1a-1c59408dbd54	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-30 13:19:21.616748
261a79be-ee9a-46c1-9af2-e188eac54efb	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	92297b2e-d413-4bdb-8ea9-c965e61e228f	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SENT_TO_KITCHEN"}	2026-11-30 13:19:22.210936
47dc0d96-bf57-4691-8af5-6007be363720	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	92297b2e-d413-4bdb-8ea9-c965e61e228f	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-11-30 13:19:22.39726
4048362b-aae9-4ca0-8d8e-b9df26398b5f	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	92297b2e-d413-4bdb-8ea9-c965e61e228f	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-30 13:19:22.776358
96eeb0e8-197c-4c2c-8559-96f0dceea25a	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	b81cc4ef-5fc8-4eb4-af1a-1c59408dbd54	\N	{"status": "READY"}	{"status": "SERVED"}	2026-11-30 13:19:23.30248
271b3c1d-8d53-4fa3-ae0a-a0ab9b642a2a	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	3fc6fce7-7eb0-45a5-b4e8-176c4f82d02b	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SENT_TO_KITCHEN"}	2026-12-01 10:37:01.713802
6f2c59f0-387d-4b53-8984-3bc2ca70d68d	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	3fc6fce7-7eb0-45a5-b4e8-176c4f82d02b	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SERVED"}	2026-12-01 10:37:01.884653
199ca720-724f-4e52-8df3-2ea36fd8b741	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	3fc6fce7-7eb0-45a5-b4e8-176c4f82d02b	\N	{"status": "SERVED"}	{"status": "READY"}	2026-12-01 10:37:01.994503
6baec268-bc60-49d1-84a4-839029ecbd8e	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	26e12701-0103-4d46-bd94-7678a0424ed7	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SENT_TO_KITCHEN"}	2026-12-01 10:37:02.414198
ea8be1de-a981-407a-8f20-9c72146ba20f	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	26e12701-0103-4d46-bd94-7678a0424ed7	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-12-01 10:37:02.411511
2a29ce9c-f87c-42fe-9778-38ee081319e0	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	26e12701-0103-4d46-bd94-7678a0424ed7	\N	{"status": "READY"}	{"status": "SERVED"}	2026-12-01 10:37:02.521294
2f34b117-8b63-4760-a777-c45dcc69c067	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	bd4d1c37-be41-4498-849d-3ba5893c6d81	\N	{"status": "READY"}	{"status": "SERVED"}	2026-12-01 12:45:27.39295
c58a5433-71fb-4b1b-b80c-3e20274f479d	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SENT_TO_KITCHEN	order	b2469b4e-cca6-435f-a3ce-19b899ab0d15	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SENT_TO_KITCHEN"}	2026-12-02 07:09:27.273731
ec211cc7-6252-4a44-b8f4-bcdc85ff3d25	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	b2469b4e-cca6-435f-a3ce-19b899ab0d15	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "READY"}	2026-12-02 07:09:29.582403
558b6281-7fae-44e8-b9c1-fb304731e059	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	b2469b4e-cca6-435f-a3ce-19b899ab0d15	\N	{"status": "READY"}	{"status": "SERVED"}	2026-12-02 07:09:30.165657
7af3e5b6-9d58-45c3-b657-eb079162fa36	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	cc9623d8-033b-4cd1-bc92-641144fb4710	\N	{"status": "SENT_TO_KITCHEN"}	{"status": "SERVED"}	2026-12-02 07:09:30.746821
34c9494f-3dbd-4dd2-a222-ef72cf9214bb	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_READY	order	cc9623d8-033b-4cd1-bc92-641144fb4710	\N	{"status": "SERVED"}	{"status": "READY"}	2026-12-02 07:09:30.83464
e1083743-2a6b-4044-b45b-4d44c4ba3539	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6e80259c-5ca1-49e6-bfcc-88040d7991e4	ORDER_SERVED	order	cc9623d8-033b-4cd1-bc92-641144fb4710	\N	{"status": "READY"}	{"status": "SERVED"}	2026-12-03 03:38:06.239198
\.


--
-- Data for Name: restaurant_crm_notifications; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.restaurant_crm_notifications (id, customer_id, outlet_id, tenant_id, channel, event_type, recipient, message_body, status, provider_ref, created_at, sent_at) FROM stdin;
9d28b36a-2d09-4c5f-bfc9-199f5bc63259	b1bd609a-612a-4d0b-a0c3-a731ab50d87d	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	WHATSAPP	BILL_RECEIPT	9638527410	Thank you for dining at our restaurant! Bill #ORD-20261127-0004 for Rs.115.50 is settled. Current points balance: 0.	SENT	WA-C70CB5A1	2026-11-27 07:08:09.407132	2026-11-27 07:08:09.407139
a9bb3ce1-ebba-496b-9a89-fda24427102a	479e408b-19c6-42e3-a146-733c787fdbfc	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	WHATSAPP	BILL_RECEIPT	6289171798	Thank you for dining at our restaurant! Bill #ORD-20261127-0005 for Rs.3013.50 is settled. Current points balance: 0.	SENT	WA-D97829C5	2026-11-27 07:14:02.850659	2026-11-27 07:14:02.850667
5a402923-51f3-4e9e-bc00-516ef67e276c	b1bd609a-612a-4d0b-a0c3-a731ab50d87d	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	WHATSAPP	BILL_RECEIPT	9638527410	Thank you for dining at our restaurant! Bill #ORD-20261127-0004 for Rs.115.50 is settled. Current points balance: 0.	SENT	WA-C3F8EA2E	2026-11-27 07:14:44.221512	2026-11-27 07:14:44.221516
528f49ed-d616-47a7-9fc3-2c86f4876cf2	caaa40c9-8368-4d88-a22d-628b7dfa1d92	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	WHATSAPP	BILL_RECEIPT	6543217890	Thank you for dining at our restaurant! Bill #ORD-20261127-0006 for Rs.966.00 is settled. Current points balance: 0.	SENT	WA-3D048183	2026-11-27 07:26:58.248325	2026-11-27 07:26:58.248334
f388d9bb-d4e9-45ab-aec9-958532d569ef	91e93d0f-416d-4787-8172-c39c1847aa7b	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	WHATSAPP	BILL_RECEIPT	9331694359	Thank you for dining at our restaurant! Bill #ORD-20261127-0007 for Rs.367.50 is settled. Current points balance: 0.	SENT	WA-33876B4A	2026-11-27 07:33:21.776387	2026-11-27 07:33:21.776563
67d0517d-90d9-4a5d-b358-d447974cc5f1	c1093e82-c024-4723-8c85-aded1b627979	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	WHATSAPP	BILL_RECEIPT	6289171795	Thank you for dining at our restaurant! Bill #ORD-20261127-0008 for Rs.1517.25 is settled. Current points balance: 0.	SENT	WA-11FAAA67	2026-11-27 07:40:02.986527	2026-11-27 07:40:02.986818
7469378e-966e-4154-b8eb-385e66ccfa6f	b1bd609a-612a-4d0b-a0c3-a731ab50d87d	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	WHATSAPP	BILL_RECEIPT	9638527410	Thank you for dining at our restaurant! Bill #ORD-20261127-0009 for Rs.451.50 is settled. Current points balance: 0.	SENT	WA-48FBBDFF	2026-11-27 08:06:28.908436	2026-11-27 08:06:28.908441
239c3f84-92ab-4f00-b642-5e0e4266bee0	595693ba-be6b-4b3b-a1e9-33b221ecbb4c	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	WHATSAPP	BILL_RECEIPT	6289171755	Thank you for dining at our restaurant! Bill #ORD-20261127-0010 for Rs.798.00 is settled. Current points balance: 0.	SENT	WA-851AC1C4	2026-11-27 08:06:39.920631	2026-11-27 08:06:39.920636
8f90c58b-9f20-4898-9275-86fa224380cc	905a8539-5de5-4025-a926-d19e48c3b6b1	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	WHATSAPP	BILL_RECEIPT	9331694536	Thank you for dining at our restaurant! Bill #ORD-20261127-0011 for Rs.766.50 is settled. Current points balance: 0.	SENT	WA-01321476	2026-11-27 08:13:39.656994	2026-11-27 08:13:39.657003
ea3d0a54-bfa7-489d-be88-39cc38d4d27e	d46c184f-7dfd-483f-9814-692144b134c8	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	WHATSAPP	BILL_RECEIPT	6325419780	Thank you for dining at our restaurant! Bill #ORD-20261127-0012 for Rs.367.50 is settled. Current points balance: 0.	SENT	WA-D17B1C2C	2026-11-27 08:27:08.86154	2026-11-27 08:27:08.861545
29f9f12c-1fc6-4f9d-bc62-3bcc4368e35d	905a8539-5de5-4025-a926-d19e48c3b6b1	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	WHATSAPP	BILL_RECEIPT	9331694536	Thank you for dining at our restaurant! Bill #ORD-20261127-0011 for Rs.766.50 is settled. Current points balance: 0.	SENT	WA-37E82994	2026-11-27 08:34:02.352019	2026-11-27 08:34:02.352031
554fd83b-9fa0-4195-b0c8-ce67d11a4509	905a8539-5de5-4025-a926-d19e48c3b6b1	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	WHATSAPP	BILL_RECEIPT	9331694536	Thank you for dining at our restaurant! Bill #ORD-20261127-0011 for Rs.766.50 is settled. Current points balance: 0.	SENT	WA-3185A5FA	2026-11-27 08:36:33.199408	2026-11-27 08:36:33.199434
9857fc15-49cb-447b-b4dd-524b7cc3fe27	8c58bbeb-7849-4208-b859-53a154eefaf4	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	WHATSAPP	BILL_RECEIPT	9632587418	Thank you for dining at our restaurant! Bill #ORD-20261127-0013 for Rs.315.00 is settled. Current points balance: 0.	SENT	WA-2BFFDE9C	2026-11-27 08:36:46.087674	2026-11-27 08:36:46.087679
520f63e5-5f01-4c18-a2ab-ff13dd713e8c	bce376e4-bb8d-4602-9f78-58b99b6cef55	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	WHATSAPP	BILL_RECEIPT	9638527418	Thank you for dining at our restaurant! Bill #ORD-20261127-0014 for Rs.441.00 is settled. Current points balance: 0.	SENT	WA-EEE893D9	2026-11-27 11:05:51.707194	2026-11-27 11:05:51.707205
\.


--
-- Data for Name: restaurant_customer_ledger; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.restaurant_customer_ledger (id, outlet_id, customer_id, tenant_id, order_id, ledger_type, transaction_type, points_delta, amount, balance_after, payment_mode, reason, notes, idempotency_key, created_at) FROM stdin;
\.


--
-- Data for Name: restaurant_customers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.restaurant_customers (id, outlet_id, home_outlet_id, tenant_id, name, phone, email, dob, anniversary, gst_number, preferences, tags, total_visits, total_spent, avg_order_value, last_visit_at, loyalty_points, credit_balance, credit_limit, opt_in_marketing, notes, is_active, created_at, updated_at) FROM stdin;
479e408b-19c6-42e3-a146-733c787fdbfc	03ed5320-1245-4830-bfb8-686d44d399b0	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	development	6289171798	\N	\N	\N	\N	{}	["NEW"]	1	3013.50	3013.50	2026-11-27 07:14:02.825996	0	0.00	0.00	t	\N	t	2026-11-27 07:11:44.033635	2026-11-27 07:14:02.845599
caaa40c9-8368-4d88-a22d-628b7dfa1d92	03ed5320-1245-4830-bfb8-686d44d399b0	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	Biswarop	6543217890	\N	\N	\N	\N	{}	["NEW"]	1	966.00	966.00	2026-11-27 07:26:58.226167	0	0.00	0.00	t	\N	t	2026-11-27 07:24:20.639154	2026-11-27 07:26:58.243642
91e93d0f-416d-4787-8172-c39c1847aa7b	03ed5320-1245-4830-bfb8-686d44d399b0	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	Debayan	9331694359	\N	\N	\N	\N	{}	["NEW"]	1	367.50	367.50	2026-11-27 07:33:21.740092	0	0.00	0.00	t	\N	t	2026-11-27 07:30:42.931089	2026-11-27 07:33:21.76375
c1093e82-c024-4723-8c85-aded1b627979	03ed5320-1245-4830-bfb8-686d44d399b0	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	Ram Das	6289171795	\N	\N	\N	\N	{}	["NEW"]	1	1517.25	1517.25	2026-11-27 07:40:02.884515	0	0.00	0.00	t	\N	t	2026-11-27 07:38:22.388442	2026-11-27 07:40:02.958573
b1bd609a-612a-4d0b-a0c3-a731ab50d87d	03ed5320-1245-4830-bfb8-686d44d399b0	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	Deb Das	9638527410	\N	\N	\N	\N	{}	["REGULAR"]	3	682.50	227.50	2026-11-27 08:06:28.865597	0	0.00	0.00	t	\N	t	2026-11-27 07:05:56.976648	2026-11-27 08:06:28.901271
595693ba-be6b-4b3b-a1e9-33b221ecbb4c	03ed5320-1245-4830-bfb8-686d44d399b0	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	Debu Das	6289171755	\N	\N	\N	\N	{}	["NEW"]	1	798.00	798.00	2026-11-27 08:06:39.908296	0	0.00	0.00	t	\N	t	2026-11-27 08:05:26.659171	2026-11-27 08:06:39.916804
d46c184f-7dfd-483f-9814-692144b134c8	03ed5320-1245-4830-bfb8-686d44d399b0	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	Mudassar Sayeed	6325419780	\N	\N	\N	\N	{}	["NEW"]	1	367.50	367.50	2026-11-27 08:27:08.829666	0	0.00	0.00	t	\N	t	2026-11-27 08:23:01.291895	2026-11-27 08:27:08.853104
905a8539-5de5-4025-a926-d19e48c3b6b1	03ed5320-1245-4830-bfb8-686d44d399b0	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	Raj Biswas	9331694536	\N	\N	\N	\N	{}	["REGULAR"]	3	2299.50	766.50	2026-11-27 08:36:33.135026	0	0.00	0.00	t	\N	t	2026-11-27 08:12:18.852668	2026-11-27 08:36:33.189242
8c58bbeb-7849-4208-b859-53a154eefaf4	03ed5320-1245-4830-bfb8-686d44d399b0	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	Priyanka	9632587418	\N	\N	\N	\N	{}	["NEW"]	1	315.00	315.00	2026-11-27 08:36:46.068875	0	0.00	0.00	t	\N	t	2026-11-27 08:35:10.087707	2026-11-27 08:36:46.075487
bce376e4-bb8d-4602-9f78-58b99b6cef55	03ed5320-1245-4830-bfb8-686d44d399b0	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	Sayar Ram	9638527418	\N	\N	\N	\N	{}	["NEW"]	1	441.00	441.00	2026-11-27 11:05:51.65625	0	0.00	0.00	t	\N	t	2026-11-27 11:04:50.995162	2026-11-27 11:05:51.692431
7740ddbe-b130-470f-8427-0e1b4dee394a	03ed5320-1245-4830-bfb8-686d44d399b0	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	sss	1234567890	sbvidbi@gmail.com	\N	\N	\N	{}	["NEW"]	0	0.00	0.00	\N	0	0.00	0.00	t	\N	t	2026-12-14 09:38:18.843985	2026-12-14 09:38:18.843992
\.


--
-- Data for Name: restaurant_grn; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.restaurant_grn (id, outlet_id, tenant_id, po_id, supplier_id, grn_number, supplier_invoice_no, invoice_date, invoice_document_url, received_date, received_by_id, total_amount, payment_status, remarks, created_at) FROM stdin;
\.


--
-- Data for Name: restaurant_grn_items; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.restaurant_grn_items (id, grn_id, ingredient_id, po_item_id, quantity_received, quantity_rejected, rejection_reason, unit, unit_price, tax_rate, tax_amount, total_price, batch_number, expiry_date) FROM stdin;
\.


--
-- Data for Name: restaurant_ingredient_categories; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.restaurant_ingredient_categories (id, outlet_id, tenant_id, name, code, storage_zone_temp, color_code, icon, description, sort_order, is_active, created_at, updated_at) FROM stdin;
898bdead-4dc5-4845-af1f-826fa0caf90f	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	Meat	MEAT	Walk-in Chiller (2°C - 4°C)	#10B981	\N	\N	0	t	2026-11-28 06:13:22.559087	2026-11-28 06:13:22.559092
\.


--
-- Data for Name: restaurant_ingredients; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.restaurant_ingredients (id, outlet_id, tenant_id, category_id, name, sku, unit, storage_zone, storage_location, current_stock, reorder_level, cost_per_unit, purchase_uom, recipe_uom, uom_conversion_factor, min_par_level, ideal_par_level, cost_per_purchase_unit, primary_supplier_id, is_perishable, shelf_life_days, last_restocked_at, image_url, is_active, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: restaurant_kitchen_events; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.restaurant_kitchen_events (id, ticket_id, actor_id, from_status, to_status, notes, created_at) FROM stdin;
b150a773-a930-43e9-ab76-687871d057eb	6e0610d1-7192-4ce5-b172-c186ee37d337	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0001-01 sent to KITCHEN	2026-11-21 10:28:43.151607
de910feb-499d-470c-a89d-98a206905e06	9a80ceb1-90e8-4e2e-bdf7-b5682ee28528	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0002-01 sent to DESSERT	2026-11-21 10:30:41.220712
8a324fa8-6a28-425c-b047-d15061bc70fd	0547a7d0-d229-4553-86a0-2f780e2864e6	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0003-01 sent to KITCHEN	2026-11-21 10:31:10.614187
08b61cb9-69ce-4f63-8605-fb4edf2f86b7	203a9dd7-26b7-4e11-8cd4-1e28552c6ce2	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0004-01 sent to DESSERT	2026-11-21 10:33:09.336978
f1c07f8a-3f27-4d9b-8710-a6eb5e869bfe	e8c3fe7d-ba82-4838-9797-d130098d824d	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0001-01 sent to DESSERT	2026-11-23 10:51:15.260768
f026a4f9-415e-4e05-8912-1c015b3967b4	bfe1254c-c39e-4205-b7e9-c281d25800e5	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0001-02 sent to KITCHEN	2026-11-23 10:51:15.291397
d6a650e0-ed2d-4c16-af79-29e18a1f54bc	17486d99-40ad-4c90-8c65-673648f6001a	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0001-01 sent to KITCHEN	2026-11-27 03:21:50.72756
2df35239-dac4-45a0-9ad2-8dfa4a714696	ec0c4f14-9925-4ee4-815e-60705ae54538	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0002-01 sent to KITCHEN	2026-11-27 03:26:04.835801
24646134-bc0c-41e6-b427-44588bbf13c6	c9c2dfc9-0ac2-4748-841a-01fbc4009dad	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0003-01 sent to KITCHEN	2026-11-27 03:54:51.008329
6ccb5afb-b4f1-4e17-a468-f716b14a7225	71fd6c4a-36d2-414d-a4e5-018b072eaa00	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0003-02 sent to TANDOOR	2026-11-27 03:54:51.072747
306c4c35-76ea-434d-9d9b-6178a7cbbab1	0e852294-842f-4b33-9b36-448f545404c0	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0003-03 sent to KITCHEN	2026-11-27 03:56:02.611718
90b1625f-9539-49b8-96e3-4a8ca03323e0	b9a4a766-ae56-48a9-a75b-afc264939acd	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0004-01 sent to DESSERT	2026-11-27 07:07:54.189655
d4a9c683-b88c-42a6-a4d0-112e91208a35	b418c8eb-232b-4597-a865-82e043e1580e	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0005-01 sent to KITCHEN	2026-11-27 07:12:01.56168
8db83519-af88-4bd0-a2dd-3b6c4637d7d0	6f98681d-66a3-4d88-a867-7defa4f040c1	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0005-02 sent to TANDOOR	2026-11-27 07:12:01.586478
5eb7c461-6be6-4508-b09d-11d6496b436d	7dd46e24-fc44-492e-8776-f9aedadb04c4	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0005-03 sent to KITCHEN	2026-11-27 07:13:22.604544
64122c35-1ea6-4ba2-9d6e-82f3eeb4fc83	d685754b-e140-4b5b-82c3-01d8c899ecf8	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0006-01 sent to KITCHEN	2026-11-27 07:24:34.007445
bef8ba2a-70ba-4e3a-b170-1ef6a01f4673	7722b03f-6df0-40f1-a593-278ce86a91a3	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0007-01 sent to KITCHEN	2026-11-27 07:30:54.721342
162cd336-7f78-4f3c-82e1-d4ab8f8b7463	b8eb034e-e244-42a5-8b7a-ebc565e565df	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0008-01 sent to KITCHEN	2026-11-27 07:38:35.827779
59173703-05ae-4a61-a80b-b393d3a6509f	4d99cda4-b15a-4037-8bff-af719756a4d7	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0008-02 sent to KITCHEN	2026-11-27 07:39:29.813701
63a4074c-9809-4011-bd10-abcf9401e4ed	b0e7d523-44d0-4ae6-b922-0a2aa707d49b	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0008-03 sent to TANDOOR	2026-11-27 07:39:29.828558
e0b5d141-4346-469a-b73d-91bfbd9c289f	f61cf6ac-90ba-439b-9cef-aa46dfe16191	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0010-01 sent to KITCHEN	2026-11-27 08:05:37.113026
287474f5-26c0-400c-9dbc-fde03fd7e8cb	bcbd48bd-63ce-41d1-91de-e8f862f88a7c	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0011-01 sent to KITCHEN	2026-11-27 08:12:25.335044
1197f9a3-450a-4f55-8575-c553ca6e31e9	1e7b82d7-da81-47a4-a527-c91f18743de7	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0012-01 sent to KITCHEN	2026-11-27 08:23:12.783779
f4ca7282-98af-4a6d-81ef-f2a1d22948f3	37900bf4-3252-4a38-8728-5b8317e9cb24	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0013-01 sent to DESSERT	2026-11-27 08:35:26.13881
3b6c7a53-0906-4774-8dde-9b8ddc452a25	cff71494-aeec-412a-9862-8ef475b5848e	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0014-01 sent to KITCHEN	2026-11-27 11:05:04.751925
c74cf456-c1b1-47c8-a10f-4aa26fc53e00	8c9860ff-853b-4967-98b3-36e1195c9a73	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0015-01 sent to KITCHEN	2026-11-27 11:06:48.229655
93ba15f3-8494-4817-9945-695023c1699c	2717001f-8d91-4003-ab73-56e4b447706b	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0016-01 sent to KITCHEN	2026-11-27 11:08:59.361445
5e2f7e44-8a64-4cb8-97e4-c9ba731f5c2f	dbc86c74-9418-44ad-9da7-38fb04c4c693	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0016-01 sent to KITCHEN	2026-11-27 11:09:01.668939
d6b7dd96-e5b5-47bc-adc9-f02d5eef611b	96ebf01b-18a9-45c9-a6d4-f416ca3cf274	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0016-02 sent to DESSERT	2026-11-27 11:09:01.700345
3592478d-5058-4a2e-802c-cd87317bde62	03c48123-ddee-4d7c-a6e2-21e574800bff	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0016-03 sent to TANDOOR	2026-11-27 11:09:01.844088
c5d0a1f7-ed49-4a3b-843d-a88745d7b9b3	dea08fc4-3c97-4844-974d-64056403eeea	862bce4a-f055-4657-a1de-fbfc49f65da4	\N	PENDING	KOT KOT-0001-01 sent to KITCHEN	2026-11-28 10:36:11.397986
4cb81b57-e202-42ed-9bbd-9535ff657d82	dc43a30c-2c82-460f-b709-c6058f224602	862bce4a-f055-4657-a1de-fbfc49f65da4	\N	PENDING	KOT KOT-0001-02 sent to DESSERT	2026-11-28 10:36:15.25938
84e2d595-7a13-43df-a1f5-ac0d034bb622	c13fa6d2-7622-40e8-b9f8-d0df2d7a0807	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0007-01 sent to KITCHEN	2026-11-28 11:43:47.482119
baf0f766-1e65-4aee-b246-f23f1a64c349	60fe0fa3-0ce6-40fd-b897-2b13cb70f626	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0008-01 sent to KITCHEN	2026-11-28 11:45:07.871772
a04257d2-b7f6-489e-8bfc-54afd368cc3c	57b5f01b-b723-4cee-b48f-f39c320b4ae6	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0001-01 sent to KITCHEN	2026-11-30 04:32:07.210054
d88453bd-64d8-4af3-8514-7fb5b295635b	d6c536dd-5795-4785-8023-0106a688e40a	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0002-01 sent to DESSERT	2026-11-30 04:40:44.819237
bfadf85e-fe11-4835-811c-07202f1af66e	21eb2555-bfdb-4b9b-8c4e-60a46a6dd1a9	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0003-01 sent to KITCHEN	2026-11-30 04:47:28.764141
201df1b8-4b1d-4bea-9f7d-2211693c13ac	b42cfb6c-925f-4f10-868a-7aba20426b7e	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0004-01 sent to DESSERT	2026-11-30 04:47:39.032867
e3264190-33a2-4729-bf6a-ae37678d81c0	b15df3b3-7a04-404c-a7f8-856703dd9455	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0005-01 sent to KITCHEN	2026-11-30 08:16:00.697835
717b4329-280f-45ba-8a9b-6254e17bcc23	7fe47bad-c238-41b8-a53f-4a0aefa94465	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0006-01 sent to KITCHEN	2026-11-30 08:16:53.151788
fd426f64-7482-47a0-8ec5-44aec79aeed4	203745ca-9764-4b2b-be45-d737d273ca17	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0007-01 sent to KITCHEN	2026-11-30 08:26:20.64935
ad033266-04e9-4b6c-953c-1a1c62e8b2dd	0add1e54-ae3d-4c3d-a194-993dee0d1e77	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0008-01 sent to KITCHEN	2026-11-30 09:16:26.414595
8bc01104-f5c6-4fa4-866a-4b9e2e89aecf	5147975b-c390-4478-aab7-e4be97e36d82	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0009-01 sent to KITCHEN	2026-11-30 09:25:26.531744
0cc65567-b715-436d-9b58-0f1518301947	1582e776-afcd-408d-9cc8-b361ec8f58d3	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0011-01 sent to KITCHEN	2026-11-30 12:15:18.657549
2b195035-ebcd-493d-b772-d9eb2dbb3079	71101d93-1865-49f6-8e90-355843fbad8e	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0012-01 sent to KITCHEN	2026-11-30 13:15:54.110364
5d3eece1-ba05-41d9-a36c-28ce42c28305	865a2c52-a332-4c1b-a157-b022d68a6ca8	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0013-01 sent to KITCHEN	2026-11-30 13:18:49.250398
ece49c1b-c9a0-4c12-850e-d388e9942f3c	371aa16c-4972-4ba2-a986-0a67932a6d0f	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0001-01 sent to KITCHEN	2026-12-01 10:34:43.405158
709b6453-4b87-40ae-97ef-e48b5870fcc8	a0893f06-0a19-4193-8498-cc5639aa2b53	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0002-01 sent to KITCHEN	2026-12-01 10:34:58.759611
c0897732-4e61-467d-ac98-6a7b8878d5cd	bbe3176c-4224-4280-9233-f253a6559932	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0003-01 sent to KITCHEN	2026-12-01 10:35:13.380974
48f3684c-edd9-4f73-a81e-60af5850dff8	853f8aa3-7af4-435e-a2c0-2eede5315ff3	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0001-01 sent to KITCHEN	2026-12-02 03:11:31.973501
3ba1b2d1-5459-4dae-8238-0321ab00f4a0	7b734e90-757f-4754-a88f-c5ef8a9934c9	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0002-01 sent to KITCHEN	2026-12-02 03:12:31.061167
372efd39-04c8-4265-9b61-d6265e71bf9c	a0f2af69-bd0a-47bc-b702-eb44848c6ed9	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0003-01 sent to KITCHEN	2026-12-02 07:08:34.995581
574d4431-fdfc-45d3-897a-0a05a16d5c8d	023a71ee-fd9e-43df-a57d-4db398922acb	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	PENDING	KOT KOT-0003-02 sent to DESSERT	2026-12-02 07:08:35.064732
\.


--
-- Data for Name: restaurant_kitchen_ticket_items; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.restaurant_kitchen_ticket_items (id, ticket_id, order_line_id, item_name, variant_name, quantity, modifiers_summary, special_instructions, status) FROM stdin;
753b9a92-368f-4c85-b3eb-da591a61bc17	6e0610d1-7192-4ce5-b172-c186ee37d337	7112313d-7d06-4ced-b339-32650a2a2577	French Fries	Standard	1	\N	\N	PENDING
1b0c33df-cf36-4392-8e6d-cf23ea7715a1	6e0610d1-7192-4ce5-b172-c186ee37d337	32358c4b-6a7e-41bc-ab82-87b54777db80	Veggie Delight Pizza	Standard	1	\N	\N	PENDING
c325f1c5-c408-47c9-98b2-67377b5b61a3	6e0610d1-7192-4ce5-b172-c186ee37d337	36ebbba6-7d28-42a2-82e6-fce9f41d17e8	Veg Grilled Sandwich	Standard	1	\N	\N	PENDING
9228267a-f280-4fbc-9fda-1f9f291dacdc	9a80ceb1-90e8-4e2e-bdf7-b5682ee28528	7126bb94-6aa5-4a13-ba97-296af83e3eba	Kulfi	Standard	1	\N	\N	PENDING
79519eea-a5ac-4868-a0ab-8ab37d40de28	0547a7d0-d229-4553-86a0-2f780e2864e6	5cb24eac-0d23-4de0-9e3f-42d5bcb64f83	Veggie Delight Pizza	Standard	1	\N	\N	PENDING
4e0468af-420d-4cd1-9054-a3ab5c225bf5	e8c3fe7d-ba82-4838-9797-d130098d824d	ecb41077-dff8-48be-b492-35097866d13b	Gajar Ka Halwa	Standard	1	\N	\N	PENDING
6bc81056-f68a-4509-9f7e-8e4ed729e851	e8c3fe7d-ba82-4838-9797-d130098d824d	a268c9ae-3e5a-41aa-93b6-e54ddb7af5e6	Kulfi	Standard	1	\N	\N	PENDING
72c92ecf-97b1-4592-9fd5-ca5938cd05cd	bfe1254c-c39e-4205-b7e9-c281d25800e5	f3169407-1853-4ca2-9e4e-87cf49b46916	French Fries	Standard	1	\N	\N	PENDING
69f61b50-8d4d-4518-bfdd-e52c5880d539	bfe1254c-c39e-4205-b7e9-c281d25800e5	ff1fb3be-70d2-4236-82b9-0a3020d4b5c8	Veg Pakora	Standard	1	\N	\N	PENDING
c7b5b96e-c8fb-4d73-86e4-9921c4503121	bcbd48bd-63ce-41d1-91de-e8f862f88a7c	133efe21-35d5-4885-a82f-56746f4f8f86	Mutton Handi Biryani	Standard	1	\N	\N	SERVED
9ecfbd33-e653-4334-8cd4-0ec7a46f54ec	bcbd48bd-63ce-41d1-91de-e8f862f88a7c	64d3f1d6-49bb-4392-a42e-6573811a9d9e	Paneer Biryani	Standard	1	\N	\N	SERVED
2e048adb-faa3-4bd3-9b99-83377a108e1c	37900bf4-3252-4a38-8728-5b8317e9cb24	9667296e-bca7-484e-b328-67e70fb5ef83	Brownie with Ice Cream	Standard	1	\N	\N	SERVED
aee83160-7734-4990-b53c-8ddcf65a6df2	37900bf4-3252-4a38-8728-5b8317e9cb24	fee55d61-0d74-4edb-99a3-c75b96a94b4a	Chocolate Brownie	Standard	1	\N	\N	SERVED
38460583-bb7b-46e5-8e06-88013e694b89	1e7b82d7-da81-47a4-a527-c91f18743de7	a59b62ad-1d03-4295-a535-f42e674a3c28	Chicken Biryani	Standard	1	\N	\N	SERVED
ce183523-4864-47ac-976d-1cd83e94f3c8	203a9dd7-26b7-4e11-8cd4-1e28552c6ce2	766c3346-2338-4115-ba90-d558645e6075	Gajar Ka Halwa	Standard	1	\N	\N	CANCELLED
1f5a0c0e-9013-45e0-9aba-8d75d3c6bcaf	17486d99-40ad-4c90-8c65-673648f6001a	4c549713-ab5e-4417-9991-e37a3349f681	Egg Biryani	Standard	1	\N	\N	CANCELLED
a4214d80-ce1d-4b9d-baf5-74ac5b600bd0	17486d99-40ad-4c90-8c65-673648f6001a	25e1aea0-01dc-42b2-b1b2-f79e2fd29dd6	Chicken Dum Biryani	Standard	1	\N	\N	CANCELLED
1830221d-0b60-4518-b6c1-2000411502b8	17486d99-40ad-4c90-8c65-673648f6001a	6714128c-c81c-49fc-b0b1-91d60e9edf80	Chicken Tikka Biryani	Standard	1	\N	\N	CANCELLED
53f90fe3-4480-40a0-8667-a284676414f5	17486d99-40ad-4c90-8c65-673648f6001a	b5bfdb7d-9a5b-4c6a-b56c-c240e4930740	Chicken Biryani	Standard	1	\N	\N	CANCELLED
da12108b-c80c-4c67-832e-a1bfbc2b2a46	17486d99-40ad-4c90-8c65-673648f6001a	7f701d93-5993-4ed8-a031-74f933d40194	Mutton Biryani	Standard	1	\N	\N	CANCELLED
6800e809-25ed-48b8-b288-367f8a7344a4	ec0c4f14-9925-4ee4-815e-60705ae54538	ea394e2e-8b76-4ab7-a9f2-eb76e0a8fdbf	Plain Steamed Rice	Standard	1	\N	\N	CANCELLED
0d2e69b3-c278-4842-8a06-96f97bab9265	c9c2dfc9-0ac2-4748-841a-01fbc4009dad	b308f913-006f-4db7-9ecd-a2429f9ff796	Butter Naan	Standard	1	\N	\N	CANCELLED
f2ef3670-6efa-433a-aeb9-6a16c2bf9c86	c9c2dfc9-0ac2-4748-841a-01fbc4009dad	d2d2052e-ad0a-47ef-a8e9-53a955a81f12	Chicken Biryani	Standard	1	\N	\N	CANCELLED
aff68d92-6949-4aec-b666-7fb758d85be6	71fd6c4a-36d2-414d-a4e5-018b072eaa00	3e1f8819-0cee-4040-8dd5-61832be47cb4	Butter Garlic Naan	Standard	1	\N	\N	CANCELLED
6e262b9a-c99a-4fe0-984a-324db5cf4e79	71fd6c4a-36d2-414d-a4e5-018b072eaa00	dd5da5e0-4436-4376-9f81-ad2cc591d284	Butter Roti	Standard	1	\N	\N	CANCELLED
671e1ba2-4596-42ec-b5dd-9ca9db7c5190	71fd6c4a-36d2-414d-a4e5-018b072eaa00	edfd2837-ce27-4ca7-a85e-10b94d9afd23	Kulcha	Standard	1	\N	\N	CANCELLED
3e4cfa05-b0d0-4398-98c9-5486bd8b14ac	0e852294-842f-4b33-9b36-448f545404c0	9badc309-0ba9-4a83-8e2e-d3aa76154477	Paneer Biryani	Standard	1	\N	\N	CANCELLED
bc598d13-1bdb-48c7-8fd2-8fc6a3c05a74	0e852294-842f-4b33-9b36-448f545404c0	80a56b81-0d1f-44b1-9260-9efb0bd3f600	Plain Steamed Rice	Standard	1	\N	\N	CANCELLED
62fa4412-d3b5-4280-b60c-8c5d278a1e07	0e852294-842f-4b33-9b36-448f545404c0	936777d5-04bf-4615-a788-503ea4eb61fd	Veg Biryani	Standard	1	\N	\N	CANCELLED
4951e203-ad5c-42a1-a345-10722ed49494	b9a4a766-ae56-48a9-a75b-afc264939acd	4e4219ca-019b-4751-a174-effb02179758	Gajar Ka Halwa	Standard	1	\N	\N	CANCELLED
bad13d60-b0a8-430a-9f24-fd11bbb6c2a3	b418c8eb-232b-4597-a865-82e043e1580e	ebe03102-f732-4917-a848-e2df5dd53545	Chicken Biryani	Standard	3	\N	\N	CANCELLED
66b30837-708c-46a3-ab3d-a70198fb936a	b418c8eb-232b-4597-a865-82e043e1580e	ad9557a8-ca9f-4d34-8713-f3c1648e6de1	Chicken Dum Biryani	Standard	4	\N	\N	CANCELLED
20a000d4-1e33-4974-bff7-45f904983dab	6f98681d-66a3-4d88-a867-7defa4f040c1	66dbc1bd-3bfd-4d01-a216-034a0aa0e126	Roomali Roti	Standard	4	\N	\N	CANCELLED
99e84f41-c5b3-4022-9a11-c68df03418ac	7dd46e24-fc44-492e-8776-f9aedadb04c4	a7ec30be-e36c-48bb-927f-7956f3d13e66	Jeera Rice	Standard	2	\N	\N	CANCELLED
4e2e6d9c-a3f6-4c1b-b727-6b35a82329b1	d685754b-e140-4b5b-82c3-01d8c899ecf8	7ee2ecf5-71c7-4f8b-859c-d1d0de072eb8	Chicken Dum Biryani	Standard	1	\N	\N	CANCELLED
89b4f802-a8aa-45e6-b106-56b4a0b19fe9	d685754b-e140-4b5b-82c3-01d8c899ecf8	187cc188-48c6-493e-99a2-7fbb7f8eadc3	Chicken Tikka Biryani	Standard	1	\N	\N	CANCELLED
9ec36b2b-acbd-4273-ab14-d7d90f1f5634	d685754b-e140-4b5b-82c3-01d8c899ecf8	ca667c26-3a1a-4693-86b3-efba6d9f545a	Egg Biryani	Standard	1	\N	\N	CANCELLED
d40561d1-2227-447b-b6ed-dcba062f7ce0	7722b03f-6df0-40f1-a593-278ce86a91a3	637c1312-b8a1-4009-b00a-143fcc85a5bc	Chicken Biryani	Standard	1	\N	\N	CANCELLED
a26a6851-e05c-4d6d-b512-84200b782865	b8eb034e-e244-42a5-8b7a-ebc565e565df	dc822190-3284-4168-8de8-1e56ecd4d134	Chicken Biryani	Standard	1	\N	\N	CANCELLED
89b86a5f-b94c-47e2-815a-beb1e52f011f	b8eb034e-e244-42a5-8b7a-ebc565e565df	98cb3bcd-4273-4656-8fea-18d56e096375	Chicken Dum Biryani	Standard	1	\N	\N	CANCELLED
e8714f5e-c0a5-425f-a5ef-934d63c66cac	b8eb034e-e244-42a5-8b7a-ebc565e565df	15724e15-a434-4b8c-aa48-16d3f6dadd93	Chicken Tikka Biryani	Standard	1	\N	\N	CANCELLED
a1a3a90d-966e-4fb4-a418-249aa11044f7	4d99cda4-b15a-4037-8bff-af719756a4d7	2475fb0f-bead-4695-9dbe-6986547d42de	Chicken Dum Biryani	Standard	1	\N	\N	CANCELLED
b3032f60-dd48-4205-a4dd-8afe053d0bc8	b0e7d523-44d0-4ae6-b922-0a2aa707d49b	7d85ae47-6ce8-481c-9068-4b0edd287cfe	Lachha Paratha	Standard	1	\N	\N	CANCELLED
292fda5a-f533-4839-8047-5934c941af97	f61cf6ac-90ba-439b-9cef-aa46dfe16191	703deb3d-f6ac-43ef-ab9f-cff93c12b741	Paneer Biryani	Standard	1	\N	\N	CANCELLED
96be24e4-e776-4cf2-9563-038beb4eb181	f61cf6ac-90ba-439b-9cef-aa46dfe16191	10da3b09-982e-4612-9709-9219bb904d33	Plain Steamed Rice	Standard	1	\N	\N	CANCELLED
d5d56c9a-42d4-4f9b-ad72-5471a4aee379	f61cf6ac-90ba-439b-9cef-aa46dfe16191	16109abf-37a0-4a19-8a96-4596ea0b7eba	Chicken Biryani	Standard	1	\N	\N	CANCELLED
9bfdf084-3b31-47d2-9a49-1b01031e42a4	cff71494-aeec-412a-9862-8ef475b5848e	0f874202-cfd0-4ca8-b4ef-9b51d0e72055	Mutton Biryani	Standard	1	\N	\N	PENDING
d78da3ca-fc18-482c-b6d1-e09763a466a2	8c9860ff-853b-4967-98b3-36e1195c9a73	7127b796-8069-457f-b5d3-3b2d9b7f948e	Chicken Dum Biryani	Standard	1	\N	\N	PENDING
54633c3b-d05d-4107-a0b8-3f3983ef6a5a	8c9860ff-853b-4967-98b3-36e1195c9a73	ead52407-95fc-4ebb-9541-d5193503721f	Egg Biryani	Standard	2	\N	\N	PENDING
686b5a7f-e350-40bc-a194-cc7d47e570f7	2717001f-8d91-4003-ab73-56e4b447706b	52ae773c-36dd-4b0c-95f8-b841a2b5bae0	Chicken Biryani	Standard	2	\N	\N	PENDING
1425aecb-7a63-4963-9f3a-44c770cddb23	2717001f-8d91-4003-ab73-56e4b447706b	76fa313f-1a02-4604-8da9-600eb8725636	Chicken Dum Biryani	Standard	1	\N	\N	PENDING
3df520cc-d184-4718-9dfa-d9ca2b1f5600	dbc86c74-9418-44ad-9da7-38fb04c4c693	a1b16b00-4452-4f26-884c-6cbb905e0d7c	Chicken Biryani	Standard	1	\N	\N	PENDING
ce8eb443-9c5c-4814-840e-71a1d73495fa	dbc86c74-9418-44ad-9da7-38fb04c4c693	3facb2a0-7c23-4a72-83f3-fc45720df240	Paneer Biryani	Standard	1	\N	\N	PENDING
34cf123c-e8ab-40f7-be6a-318f89532321	96ebf01b-18a9-45c9-a6d4-f416ca3cf274	d7e2dbf6-990c-4228-bb90-0d1d556e3042	Brownie with Ice Cream	Standard	1	\N	\N	PENDING
50c2a316-edc7-4733-87af-fa63d92a4936	96ebf01b-18a9-45c9-a6d4-f416ca3cf274	a01f2256-748f-4ecc-b2bc-c34d445f4506	Chocolate Brownie	Standard	1	\N	\N	PENDING
1e11229f-75e9-4217-8b9d-5dfe33b878ea	03c48123-ddee-4d7c-a6e2-21e574800bff	0593ac18-bcca-43a9-9df0-16b32d65200f	Butter Roti	Standard	1	\N	\N	PENDING
a22712df-8ce0-4f37-9d1f-c39b555c9d6a	dea08fc4-3c97-4844-974d-64056403eeea	cbd602f8-12bb-41b9-add5-835f1323eb0c	Veg Pakora	Standard	1	\N	\N	PENDING
b2b15230-46a7-47bc-b8c0-be8b4cd17381	dea08fc4-3c97-4844-974d-64056403eeea	1d66ce38-2db5-43c8-9f83-eec8332caba7	Chicken Shawarma Roll	Standard	1	\N	\N	PENDING
a38df4e9-1bcc-41c2-bc3b-ae1893cf32d7	dea08fc4-3c97-4844-974d-64056403eeea	4de0b795-e758-4cf0-92c5-1dc253c6cd48	Chicken Tikka Biryani	Standard	1	\N	\N	PENDING
0cf86f1b-87a5-43a0-9d0a-885502f99a2b	dc43a30c-2c82-460f-b709-c6058f224602	69012557-d683-4695-b54f-af145be5cd31	Kulfi	Standard	1	\N	\N	PENDING
82c79d6d-f601-401f-87bb-f49876021758	c13fa6d2-7622-40e8-b9f8-d0df2d7a0807	120118b0-2a90-4588-a076-938097f2d007	Chicken Biryani	Standard	1	\N	\N	PENDING
4e85eb65-48db-46cf-af22-9a0e287137f4	60fe0fa3-0ce6-40fd-b897-2b13cb70f626	66c1b63f-9c7a-4398-b710-9f0c7431a8df	Chicken Dum Biryani	Standard	1	\N	\N	PENDING
a492cb5b-942e-428d-af16-bce8600acb6e	d6c536dd-5795-4785-8023-0106a688e40a	e032fb9d-e05a-489f-a0fe-52d9d5b51269	Gajar Ka Halwa	Standard	1	\N	\N	PENDING
f808f965-9ab8-4295-9135-8aea0bd58d0b	21eb2555-bfdb-4b9b-8c4e-60a46a6dd1a9	9e1f724d-94f9-4e32-bcdb-5423bc0bbb92	Chana Masala	Standard	1	\N	\N	PENDING
a1d7ce1f-feb2-4be8-98ea-d8e4b0ca96ba	b42cfb6c-925f-4f10-868a-7aba20426b7e	f2e5cc9c-4761-4918-ac44-8f2533c57af0	Kulfi	Standard	1	\N	\N	PENDING
9779725a-ca94-4d76-a501-2c711c956ea7	b15df3b3-7a04-404c-a7f8-856703dd9455	306911ce-0229-4bc8-9c38-bdec776a7291	French Fries	Standard	1	\N	\N	CANCELLED
6feb98e2-c607-411f-9c0a-2b29d34dc5ac	7fe47bad-c238-41b8-a53f-4a0aefa94465	30bc74e1-d54d-40e6-b650-7ecab35205eb	French Fries	Standard	1	\N	\N	CANCELLED
7e2d7473-e443-4afa-9b0b-3fbccd979559	203745ca-9764-4b2b-be45-d737d273ca17	bec8b4af-9425-4faf-9f47-d005f970bfad	French Fries	Standard	1	\N	\N	PENDING
efa96679-9ae7-46f5-9999-9babba9c7ad8	57b5f01b-b723-4cee-b48f-f39c320b4ae6	b5d96fee-4704-4dfe-bf7a-74fa1f24eb42	French Fries	Standard	1	\N	\N	CANCELLED
4c14b1f6-e972-4044-adae-65361147751c	0add1e54-ae3d-4c3d-a194-993dee0d1e77	06dd7f58-6f33-4a9e-940f-145a7874bc44	French Fries	Standard	1	\N	\N	PENDING
9adc749d-83fb-4a92-8390-5adfd8697e87	5147975b-c390-4478-aab7-e4be97e36d82	70c77bc1-cc35-4005-9757-372cb763c06e	Kadai Paneer	Standard	1	\N	\N	PENDING
1804c5b7-3ba8-4b92-8ff3-e8b38c875c6e	5147975b-c390-4478-aab7-e4be97e36d82	007663bd-1eb6-40f3-be06-4e66b689565f	Veg Grilled Sandwich	Standard	1	\N	\N	PENDING
32fe10dd-c8e7-4154-88d8-81fcd1bd520b	5147975b-c390-4478-aab7-e4be97e36d82	ef462d0a-6b65-4952-a73a-c05f697e8a15	Veggie Delight Pizza	Standard	1	\N	\N	PENDING
e728f3da-5147-4b33-85bd-5bdac7367fce	1582e776-afcd-408d-9cc8-b361ec8f58d3	030d6a43-5404-4a9e-b9eb-a57e2c179bf8	Veggie Delight Pizza	Standard	1	\N	\N	CANCELLED
a0a56b24-4c4b-4225-9a00-d8396014d1b9	71101d93-1865-49f6-8e90-355843fbad8e	4ca6998f-b7b0-49ce-8220-3c38309b1382	Chicken Biryani	Standard	1	\N	\N	PENDING
6454268d-e62b-4a8b-95ae-6a030079ea2e	71101d93-1865-49f6-8e90-355843fbad8e	e8d138ff-7dc3-4837-ad26-8074f00a18cc	French Fries	Standard	1	Maayo	\N	PENDING
2dcc858c-81c0-4757-8051-1075e6d165cc	865a2c52-a332-4c1b-a157-b022d68a6ca8	d084c823-d456-488a-88d1-2110b0165846	Chicken Biryani	Standard	1	\N	\N	PENDING
d6cf1696-e04b-4fcc-a5b8-a4b8a5ff59eb	865a2c52-a332-4c1b-a157-b022d68a6ca8	7c4a04e9-19a1-4fea-9dd2-9e66b4f4850f	Chicken Tikka Biryani	Standard	1	\N	\N	PENDING
fa192d35-59bc-4a9c-a041-a4a93270f041	371aa16c-4972-4ba2-a986-0a67932a6d0f	0731aff8-9030-4824-a3de-2164a2a1385c	Kadai Paneer	Standard	1	\N	\N	PENDING
f9d12654-4a86-4e91-81a8-a72f46e4afd4	371aa16c-4972-4ba2-a986-0a67932a6d0f	7f2c0f0e-03a2-4346-a4b7-0d691b1607e9	Egg Biryani	Standard	1	\N	\N	PENDING
1136bc3b-83f7-4f58-81ca-b58a06fa5212	a0893f06-0a19-4193-8498-cc5639aa2b53	4a740c9a-99eb-43b4-a761-a02e77001996	Kadai Paneer	Standard	1	\N	\N	PENDING
1362e4a6-015d-445c-a239-2e6a7e397bdb	a0893f06-0a19-4193-8498-cc5639aa2b53	84a465a6-e52f-413c-915b-561eb7b7d9aa	Egg Biryani	Standard	1	\N	\N	PENDING
1609e4fa-3e75-4278-8af8-7d89ff835d71	bbe3176c-4224-4280-9233-f253a6559932	52c574a6-f94a-41bf-8eef-a090f55ab6f0	Kadai Paneer	Standard	1	\N	\N	PENDING
c301837c-a285-4cf7-bc37-8711c31d07ef	bbe3176c-4224-4280-9233-f253a6559932	6c66ee1f-d059-434f-ab4e-90c9f5c4173e	Egg Biryani	Standard	1	\N	\N	PENDING
a2a97f12-ddc8-4256-bb09-2ea3a7566419	853f8aa3-7af4-435e-a2c0-2eede5315ff3	3a108eea-636f-43dd-9946-af056cb35b26	Veggie Delight Pizza	Standard	1	\N	\N	PENDING
4a596a6e-2599-4542-9151-12d118b94648	853f8aa3-7af4-435e-a2c0-2eede5315ff3	e0068e26-a6c4-4076-b7b1-5c1a6c5337cb	Veg Grilled Sandwich	Standard	1	\N	\N	PENDING
c1e26a96-3877-4a0d-ba20-750014ef6a43	853f8aa3-7af4-435e-a2c0-2eede5315ff3	b72d6da6-6dca-404c-be80-65a98045cb63	Plain Steamed Rice	Standard	1	\N	\N	PENDING
c095047e-ef21-450b-9433-880a26532647	7b734e90-757f-4754-a88f-c5ef8a9934c9	3a0dda67-326f-419c-83d1-2e4905b9ac09	Veggie Delight Pizza	Standard	1	\N	\N	PENDING
d386ddb7-f49d-465f-a103-136328b33f35	7b734e90-757f-4754-a88f-c5ef8a9934c9	0e83a0b7-81cf-4845-899d-1066e9e7877b	Veg Grilled Sandwich	Standard	1	\N	\N	PENDING
1a0acaf4-c508-4ffc-8b99-68877006b05c	7b734e90-757f-4754-a88f-c5ef8a9934c9	ffb31671-caa4-4734-b333-f25257163db7	Plain Steamed Rice	Standard	1	\N	\N	PENDING
9a542619-f2b9-4580-8580-0a5af68cee7b	a0f2af69-bd0a-47bc-b702-eb44848c6ed9	c59287cc-70bf-4cdf-918c-badf63640820	Plain Steamed Rice	Standard	2	\N	\N	PENDING
43b2388d-78fa-4ec1-aaca-270a5be5cc89	a0f2af69-bd0a-47bc-b702-eb44848c6ed9	40e4657c-1dc7-41d4-b5da-5eb519e45b9c	Kadai Paneer	Standard	1	\N	\N	PENDING
16d3a83e-52bb-4898-a999-0205a42efdec	a0f2af69-bd0a-47bc-b702-eb44848c6ed9	278128ed-de55-44c1-bb29-e899c4ce6696	Chana Masala	Standard	1	\N	\N	PENDING
e70fdbaa-6a9c-4476-b9ee-c740cdec2b17	a0f2af69-bd0a-47bc-b702-eb44848c6ed9	68a684f4-b95e-4f12-9ebb-0fa1d0ca1098	Egg Biryani	Standard	1	\N	\N	PENDING
89dc01c9-7b54-40fc-8e5f-e4641a5b4fd8	a0f2af69-bd0a-47bc-b702-eb44848c6ed9	d48fde83-1a4c-467b-960d-d261f5b3946b	Mix Veg Curry	Standard	1	\N	\N	PENDING
b04ceae0-88f0-4cfd-b9cc-bc1936f97eca	a0f2af69-bd0a-47bc-b702-eb44848c6ed9	e3533b01-5f5c-4f7c-a68b-8078b7d99b9e	Veg Grilled Sandwich	Standard	1	\N	\N	PENDING
41635bab-3be7-4905-a2b2-55d2fc1629a8	023a71ee-fd9e-43df-a57d-4db398922acb	2d31a751-88cc-439d-867c-9e55250a382b	Kulfi	Standard	1	\N	\N	PENDING
470a9b03-cf60-4da1-a9d9-06c8a705f776	023a71ee-fd9e-43df-a57d-4db398922acb	40241922-206c-48df-8184-b46d60ee5452	Kheer	Standard	1	\N	\N	PENDING
\.


--
-- Data for Name: restaurant_kitchen_tickets; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.restaurant_kitchen_tickets (id, order_id, ticket_number, station, status, server_user_id, notes, is_reprint, reprint_count, created_at, completed_at) FROM stdin;
6e0610d1-7192-4ce5-b172-c186ee37d337	c7798e71-81d1-4c7f-8c57-b6d62ad98c9c	KOT-0001-01	KITCHEN	PENDING	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-21 10:28:43.129225	\N
9a80ceb1-90e8-4e2e-bdf7-b5682ee28528	9ee122f7-4168-4b5b-96a1-d074bfcf8b63	KOT-0002-01	DESSERT	PENDING	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-21 10:30:41.200648	\N
0547a7d0-d229-4553-86a0-2f780e2864e6	a12c1241-06c0-4a27-8e34-fbd76766cec2	KOT-0003-01	KITCHEN	PENDING	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-21 10:31:10.592213	\N
e8c3fe7d-ba82-4838-9797-d130098d824d	295040ce-240b-47d4-bca1-4927c3b23cb3	KOT-0001-01	DESSERT	PENDING	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-23 10:51:15.235015	\N
bfe1254c-c39e-4205-b7e9-c281d25800e5	295040ce-240b-47d4-bca1-4927c3b23cb3	KOT-0001-02	KITCHEN	PENDING	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-23 10:51:15.248975	\N
bcbd48bd-63ce-41d1-91de-e8f862f88a7c	b61f6382-5790-40c8-93b0-1dfea7e70878	KOT-0011-01	KITCHEN	SERVED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-27 08:12:25.318037	2026-11-27 09:06:41.340656
37900bf4-3252-4a38-8728-5b8317e9cb24	0003493f-b4dc-4608-b08f-bd12141d87c0	KOT-0013-01	DESSERT	SERVED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-27 08:35:25.804506	2026-11-27 09:06:41.340656
1e7b82d7-da81-47a4-a527-c91f18743de7	7965d622-f6b1-4069-901f-1170e118f001	KOT-0012-01	KITCHEN	SERVED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-27 08:23:12.733503	2026-11-27 09:06:41.340656
203a9dd7-26b7-4e11-8cd4-1e28552c6ce2	3bfcd589-a138-4535-a47d-0e2ba4df7c08	KOT-0004-01	DESSERT	CANCELLED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-21 10:33:09.316764	2026-11-27 09:06:41.340656
17486d99-40ad-4c90-8c65-673648f6001a	2610c5a1-db11-46f9-83ae-c733adb06a4f	KOT-0001-01	KITCHEN	CANCELLED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-27 03:21:50.672745	2026-11-27 09:06:41.340656
ec0c4f14-9925-4ee4-815e-60705ae54538	57fb6df4-de6a-4cd1-bf02-1ba0d4a2cbe0	KOT-0002-01	KITCHEN	CANCELLED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-27 03:26:04.814851	2026-11-27 09:06:41.340656
c9c2dfc9-0ac2-4748-841a-01fbc4009dad	0a560353-8042-4294-8019-cb64f9218ef6	KOT-0003-01	KITCHEN	CANCELLED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-27 03:54:50.952032	2026-11-27 09:06:41.340656
71fd6c4a-36d2-414d-a4e5-018b072eaa00	0a560353-8042-4294-8019-cb64f9218ef6	KOT-0003-02	TANDOOR	CANCELLED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-27 03:54:50.991021	2026-11-27 09:06:41.340656
0e852294-842f-4b33-9b36-448f545404c0	0a560353-8042-4294-8019-cb64f9218ef6	KOT-0003-03	KITCHEN	CANCELLED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-27 03:56:02.541396	2026-11-27 09:06:41.340656
b9a4a766-ae56-48a9-a75b-afc264939acd	550d85f8-6c01-4318-a464-d9f536123748	KOT-0004-01	DESSERT	CANCELLED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-27 07:07:54.166022	2026-11-27 09:06:41.340656
b418c8eb-232b-4597-a865-82e043e1580e	594e218d-a4d0-4eb6-9261-3454824a1cd8	KOT-0005-01	KITCHEN	CANCELLED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-27 07:12:01.544086	2026-11-27 09:06:41.340656
6f98681d-66a3-4d88-a867-7defa4f040c1	594e218d-a4d0-4eb6-9261-3454824a1cd8	KOT-0005-02	TANDOOR	CANCELLED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-27 07:12:01.55595	2026-11-27 09:06:41.340656
7dd46e24-fc44-492e-8776-f9aedadb04c4	594e218d-a4d0-4eb6-9261-3454824a1cd8	KOT-0005-03	KITCHEN	CANCELLED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-27 07:13:22.588674	2026-11-27 09:06:41.340656
d685754b-e140-4b5b-82c3-01d8c899ecf8	2bb2f513-8cc5-4b13-b6d7-9a58e5c3f629	KOT-0006-01	KITCHEN	CANCELLED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-27 07:24:33.986753	2026-11-27 09:06:41.340656
7722b03f-6df0-40f1-a593-278ce86a91a3	0321a4dc-df48-4d7f-a156-7815d987f87e	KOT-0007-01	KITCHEN	CANCELLED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-27 07:30:54.700245	2026-11-27 09:06:41.340656
b8eb034e-e244-42a5-8b7a-ebc565e565df	6063d6d4-11ba-4fea-b0ad-682888dd5fac	KOT-0008-01	KITCHEN	CANCELLED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-27 07:38:35.79774	2026-11-27 09:06:41.340656
4d99cda4-b15a-4037-8bff-af719756a4d7	6063d6d4-11ba-4fea-b0ad-682888dd5fac	KOT-0008-02	KITCHEN	CANCELLED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-27 07:39:29.803028	2026-11-27 09:06:41.340656
b0e7d523-44d0-4ae6-b922-0a2aa707d49b	6063d6d4-11ba-4fea-b0ad-682888dd5fac	KOT-0008-03	TANDOOR	CANCELLED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-27 07:39:29.810537	2026-11-27 09:06:41.340656
f61cf6ac-90ba-439b-9cef-aa46dfe16191	1553c52c-5d54-47f5-a57b-73e403ed102d	KOT-0010-01	KITCHEN	CANCELLED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-27 08:05:37.091477	2026-11-27 09:06:41.340656
cff71494-aeec-412a-9862-8ef475b5848e	fb39d9a2-4b31-47af-beef-21c6a51f4493	KOT-0014-01	KITCHEN	PENDING	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-27 11:05:04.717771	\N
8c9860ff-853b-4967-98b3-36e1195c9a73	20c2bd77-325a-4e3b-879f-3d7152b840f7	KOT-0015-01	KITCHEN	PENDING	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-27 11:06:48.185528	\N
2717001f-8d91-4003-ab73-56e4b447706b	48a9e262-2682-415c-97db-f474fd09c535	KOT-0016-01	KITCHEN	PENDING	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-27 11:08:59.326298	\N
dbc86c74-9418-44ad-9da7-38fb04c4c693	a0c4ee5c-a119-48f1-97d4-44fb4d9cd135	KOT-0016-01	KITCHEN	PENDING	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-27 11:09:01.645577	\N
96ebf01b-18a9-45c9-a6d4-f416ca3cf274	a0c4ee5c-a119-48f1-97d4-44fb4d9cd135	KOT-0016-02	DESSERT	PENDING	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-27 11:09:01.659153	\N
03c48123-ddee-4d7c-a6e2-21e574800bff	a0c4ee5c-a119-48f1-97d4-44fb4d9cd135	KOT-0016-03	TANDOOR	PENDING	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-27 11:09:01.687824	\N
dea08fc4-3c97-4844-974d-64056403eeea	af28548b-62a7-4425-baac-58900fb31e31	KOT-0001-01	KITCHEN	PENDING	862bce4a-f055-4657-a1de-fbfc49f65da4	\N	f	0	2026-11-28 10:36:11.33381	\N
dc43a30c-2c82-460f-b709-c6058f224602	af28548b-62a7-4425-baac-58900fb31e31	KOT-0001-02	DESSERT	PENDING	862bce4a-f055-4657-a1de-fbfc49f65da4	\N	f	0	2026-11-28 10:36:11.365075	\N
c13fa6d2-7622-40e8-b9f8-d0df2d7a0807	23c95f57-bd1e-4fd1-b002-e5a15a8c2998	KOT-0007-01	KITCHEN	PENDING	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-28 11:43:47.462462	\N
60fe0fa3-0ce6-40fd-b897-2b13cb70f626	b064153c-d8f5-495f-9857-4c9d1f0e6912	KOT-0008-01	KITCHEN	PENDING	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-28 11:45:07.811591	\N
d6c536dd-5795-4785-8023-0106a688e40a	97f55c4f-074a-4804-8423-edb53b0ce5bf	KOT-0002-01	DESSERT	PENDING	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-30 04:40:44.783617	\N
21eb2555-bfdb-4b9b-8c4e-60a46a6dd1a9	367e2ea5-100a-4008-ac90-09147a9f3b16	KOT-0003-01	KITCHEN	PENDING	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-30 04:47:28.746924	\N
b42cfb6c-925f-4f10-868a-7aba20426b7e	003d152e-95d8-4c26-be95-53253cf49db6	KOT-0004-01	DESSERT	PENDING	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-30 04:47:39.025506	\N
b15df3b3-7a04-404c-a7f8-856703dd9455	8431ebde-25bd-44a5-b8dd-ed20623832b1	KOT-0005-01	KITCHEN	CANCELLED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-30 08:16:00.612897	2026-11-30 13:46:39.466908
7fe47bad-c238-41b8-a53f-4a0aefa94465	b6096d59-604f-43e5-96a5-3170cffe030e	KOT-0006-01	KITCHEN	CANCELLED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-30 08:16:53.130247	2026-11-30 13:47:03.844866
203745ca-9764-4b2b-be45-d737d273ca17	bb06300b-4028-4d5c-9b7b-a780045eeb69	KOT-0007-01	KITCHEN	PENDING	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-30 08:26:20.611484	\N
57b5f01b-b723-4cee-b48f-f39c320b4ae6	9788c529-8648-4cbb-931e-5e63db0e58c6	KOT-0001-01	KITCHEN	CANCELLED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-30 04:32:07.179126	2026-11-30 13:58:09.5425
0add1e54-ae3d-4c3d-a194-993dee0d1e77	8b52a374-fa73-4833-953e-a927f5e7a59e	KOT-0008-01	KITCHEN	PENDING	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-30 09:16:26.37759	\N
5147975b-c390-4478-aab7-e4be97e36d82	a80b4719-f369-402a-934b-23cc29955399	KOT-0009-01	KITCHEN	PENDING	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-30 09:25:26.483896	\N
1582e776-afcd-408d-9cc8-b361ec8f58d3	8b9ac5d1-e6d4-4ae6-a8d9-342c16157a67	KOT-0011-01	KITCHEN	CANCELLED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-30 12:15:18.622987	2026-11-30 17:46:11.227668
71101d93-1865-49f6-8e90-355843fbad8e	b81cc4ef-5fc8-4eb4-af1a-1c59408dbd54	KOT-0012-01	KITCHEN	PENDING	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-30 13:15:54.053718	\N
865a2c52-a332-4c1b-a157-b022d68a6ca8	92297b2e-d413-4bdb-8ea9-c965e61e228f	KOT-0013-01	KITCHEN	PENDING	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-11-30 13:18:49.229061	\N
371aa16c-4972-4ba2-a986-0a67932a6d0f	3fc6fce7-7eb0-45a5-b4e8-176c4f82d02b	KOT-0001-01	KITCHEN	PENDING	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-12-01 10:34:43.376445	\N
a0893f06-0a19-4193-8498-cc5639aa2b53	26e12701-0103-4d46-bd94-7678a0424ed7	KOT-0002-01	KITCHEN	PENDING	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-12-01 10:34:58.745579	\N
bbe3176c-4224-4280-9233-f253a6559932	bd4d1c37-be41-4498-849d-3ba5893c6d81	KOT-0003-01	KITCHEN	PENDING	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-12-01 10:35:13.296855	\N
853f8aa3-7af4-435e-a2c0-2eede5315ff3	b2469b4e-cca6-435f-a3ce-19b899ab0d15	KOT-0001-01	KITCHEN	PENDING	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-12-02 03:11:31.950588	\N
7b734e90-757f-4754-a88f-c5ef8a9934c9	2b63c741-325d-4bc4-ab59-21e3d281a122	KOT-0002-01	KITCHEN	PENDING	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-12-02 03:12:31.024325	\N
a0f2af69-bd0a-47bc-b702-eb44848c6ed9	cc9623d8-033b-4cd1-bc92-641144fb4710	KOT-0003-01	KITCHEN	PENDING	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-12-02 07:08:34.965068	\N
023a71ee-fd9e-43df-a57d-4db398922acb	cc9623d8-033b-4cd1-bc92-641144fb4710	KOT-0003-02	DESSERT	PENDING	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	f	0	2026-12-02 07:08:34.985008	\N
\.


--
-- Data for Name: restaurant_loyalty_rules; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.restaurant_loyalty_rules (id, tenant_id, outlet_id, earn_per_rupees, point_value_inr, min_order_for_redeem, max_redeem_pct, points_expiry_days, is_active, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: restaurant_menu_categories; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.restaurant_menu_categories (id, outlet_id, tenant_id, name, description, icon_emoji, sort_order, is_active, created_at, updated_at) FROM stdin;
2b055755-e2fe-4008-9f24-54809429cc0f	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	North Indian	\N	🍲	0	t	2026-10-26 05:23:06.119605	2026-10-26 05:23:06.119609
45890870-1113-4fe0-bc8d-407d5eb87d07	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	Desserts Special	\N	🍨	0	t	2026-10-26 05:10:45.467017	2026-10-26 05:10:45.467021
515923e2-9aad-4716-929e-c67fe871bdb0	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	Pizza	\N	🥘	0	t	2026-10-29 07:10:10.328826	2026-10-29 07:10:10.328831
55dd5528-072f-405a-bf33-d5997c0882b8	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	Biryani	\N	🍲	0	t	2026-10-30 07:53:27.733385	2026-10-31 04:03:56.967
611f9af5-ed32-48f2-a036-752138508651	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	Tandoor	\N	🫓	0	t	2026-10-26 04:54:10.782618	2026-10-26 06:55:16.921326
6bdff183-3e2c-45c2-93eb-1460223d5212	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	Biryani	\N	🍽️	0	t	2026-10-30 07:53:17.340208	2026-10-30 07:53:17.340213
70ea9d9d-de77-4150-af88-735a0f94048a	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	Desserts	\N	🧀	0	t	2026-10-30 07:53:27.744567	2026-10-31 04:04:23.074846
77d875a1-b251-4360-8e21-b6ba13b0f5e6	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	Desserts	\N	🍽️	0	t	2026-10-30 07:53:17.360472	2026-10-30 07:53:17.360473
916dd80d-ee58-4157-a4f8-d95faa491d08	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	Breads	\N	🍞	0	t	2026-10-30 07:53:27.739186	2026-10-31 04:04:03.679569
ae4e7bfb-647e-428a-bb0e-f4ad5bb212b6	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	Tandoor	\N	🍽️	0	t	2026-10-30 07:53:17.354711	2026-10-30 07:53:17.354713
bc866b06-43a7-47b6-885a-08f3ccd3af42	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	Breads	\N	🍽️	0	t	2026-10-30 07:53:17.358743	2026-10-30 07:53:17.358745
\.


--
-- Data for Name: restaurant_menu_items; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.restaurant_menu_items (id, outlet_id, tenant_id, category_id, name, short_code, description, image_url, item_type, prep_station, tax_rate, price, takeaway_price, delivery_price, variant_prices, badge, is_available, is_active, created_at, updated_at, addons) FROM stdin;
092161de-47ab-452d-a5ca-98c965f98043	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Veg Pakora	VPK	Mixed vegetable fritters.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian%20Fast%20Food%20Chicken.jpg	VEG	KITCHEN	5.00	130.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.841714	2026-10-30 08:54:50.841717	[]
096b621a-4d66-435e-af70-7151fc28b3ae	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	70ea9d9d-de77-4150-af88-735a0f94048a	Kulfi	KULF	Traditional Indian frozen milk dessert.	https://commons.wikimedia.org/wiki/Special:FilePath/Aloe%20vera%20halwa.jpg	VEG	DESSERT	5.00	70.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.733545	2026-10-30 08:54:50.733547	[]
0aeccbef-2f4c-45f1-85e8-87bedae7fcfa	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	515923e2-9aad-4716-929e-c67fe871bdb0	Veggie Delight Pizza	VDP	Loaded vegetable pizza with mozzarella.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian%20cuisine-01.jpg	VEG	KITCHEN	5.00	280.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.716317	2026-10-30 08:54:50.716319	[]
0c6b90a1-8da8-4478-9d05-d119625f74ba	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Veg Grilled Sandwich	VGS	Grilled sandwich with vegetables and cheese.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian%20cuisine-01.jpg	VEG	KITCHEN	5.00	130.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.754988	2026-10-30 08:54:50.754991	[]
0eb2e715-d383-4feb-bb1d-3014adea9277	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Kadai Paneer	KP	Paneer tossed with peppers and kadai spices.	https://commons.wikimedia.org/wiki/Special:FilePath/Cheese%20naan%2020260427%20-%2002.jpg	VEG	KITCHEN	5.00	280.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.650119	2026-10-30 08:54:50.65012	[]
0f32be16-1565-4a9e-98fc-a1ec2c2d33e6	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	55dd5528-072f-405a-bf33-d5997c0882b8	Plain Steamed Rice	PSR	Fluffy steamed basmati rice.	https://commons.wikimedia.org/wiki/Special:FilePath/Fried%20Rice%20and%20Sweet%20%26%20Sour%20Stir%20fry.jpg	VEG	KITCHEN	5.00	130.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.630848	2026-10-30 08:54:50.630849	[]
1011fbd4-ef91-48af-b407-e541c4d6f7bd	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Mix Veg Curry	MVC	Seasonal vegetables in a mild curry.	https://commons.wikimedia.org/wiki/Special:FilePath/Pakora%20in%20India%20February%202013.jpg	VEG	KITCHEN	5.00	220.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.653643	2026-10-30 08:54:50.653644	[]
107972ea-8dc0-463f-a30a-f0d4ce17dee7	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	55dd5528-072f-405a-bf33-d5997c0882b8	Egg Biryani	EB	Fragrant basmati rice served with boiled egg.	https://commons.wikimedia.org/wiki/Special:FilePath/Chicken%20Tikka%20Masala%20and%20Kadai%20Paneer.jpg	EGG	KITCHEN	5.00	220.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.620829	2026-10-30 08:54:50.620832	[]
110a3f4b-f781-4fcc-b024-78826df2ead5	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Chana Masala	CM	Chickpeas simmered in Punjabi masala.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian%20Fast%20Food%20Chicken.jpg	VEG	KITCHEN	5.00	200.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.655101	2026-10-30 08:54:50.655102	[]
116ca729-7f91-425c-a8e2-6033c7dd0e63	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	70ea9d9d-de77-4150-af88-735a0f94048a	Chocolate Brownie	CBR	Rich chocolate brownie.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian%20Omelette.jpg	VEG	DESSERT	5.00	120.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.722917	2026-10-30 08:54:50.72292	[]
11aa0a34-c597-4cfd-8d3d-806ffca1082f	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	916dd80d-ee58-4157-a4f8-d95faa491d08	Roomali Roti	RR	Thin and soft roomali roti.	https://commons.wikimedia.org/wiki/Special:FilePath/LalMaans.JPG	VEG	TANDOOR	5.00	35.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.642049	2026-10-30 08:54:50.64205	[]
12acb8a9-4f9d-404c-854a-9861cb973662	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	70ea9d9d-de77-4150-af88-735a0f94048a	Kheer	KHR	Traditional rice pudding with cardamom.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian%20cuisine%20from%20South%20india.jpg	VEG	DESSERT	5.00	80.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.730641	2026-10-30 08:54:50.730643	[]
15c8b010-6789-4494-8cdf-14207bbdc8a4	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	70ea9d9d-de77-4150-af88-735a0f94048a	Brownie with Ice Cream	BIC	Warm chocolate brownie served with ice cream.	https://commons.wikimedia.org/wiki/Special:FilePath/Pakora%20in%20India%20February%202013.jpg	VEG	DESSERT	5.00	180.00	\N	\N	[]	Popular	t	t	2026-10-30 08:54:50.725835	2026-10-30 08:54:50.725838	[]
1636121e-75d7-4616-a573-654123306cf6	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Masala Omelette	MO	Two-egg omelette with onion, chilli and herbs.	https://commons.wikimedia.org/wiki/Special:FilePath/LalMaans.JPG	EGG	KITCHEN	5.00	100.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.867494	2026-10-30 08:54:50.867499	[]
16da8678-c849-4f54-8e08-9137e54fb85e	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Chicken Shawarma Roll	CSR	Flatbread roll filled with spiced chicken.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian%20dish.jpg	NON_VEG	KITCHEN	5.00	180.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.858738	2026-10-30 08:54:50.858742	[]
17a54ed0-c31a-48cc-92d3-c6038659b84b	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	611f9af5-ed32-48f2-a036-752138508651	Tandoori Mushroom	TM	Mushrooms marinated and roasted in tandoor.	https://commons.wikimedia.org/wiki/Special:FilePath/Fried%20Rice%20and%20Sweet%20%26%20Sour%20Stir%20fry.jpg	VEG	TANDOOR	5.00	240.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.680857	2026-10-30 08:54:50.680859	[]
1d7bb351-950d-4af9-9781-052b31178e52	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	55dd5528-072f-405a-bf33-d5997c0882b8	Chicken Tikka Biryani	CTB	Basmati rice layered with chicken tikka.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian%20Omelette.jpg	NON_VEG	KITCHEN	5.00	360.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.626812	2026-10-30 08:54:50.626813	[]
2369984a-8526-49bf-a270-342d13dcb51b	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	70ea9d9d-de77-4150-af88-735a0f94048a	Rasmalai	RSM	Soft rasmalai discs in saffron milk.	https://commons.wikimedia.org/wiki/Special:FilePath/Fried%20Rice%20and%20Sweet%20%26%20Sour%20Stir%20fry.jpg	VEG	DESSERT	5.00	90.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.729421	2026-10-30 08:54:50.729424	[]
2544be70-4c6d-4625-ae0a-393de8f3d33f	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Onion Rings	OR	Crispy battered onion rings.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian%20Omelette.jpg	VEG	KITCHEN	5.00	110.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.835723	2026-10-30 08:54:50.835727	[]
29bcc9e9-9132-4c60-b510-857dd743564e	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Chicken Biriyani	CB	Chicken biryani is a classic South Asian mixed rice dish made with tender, spiced chicken, fragrant basmati rice, and aromatic herbs.	https://www.cubesnjuliennes.com/wp-content/uploads/2020/07/Chicken-Biryani-Recipe.jpg	NON_VEG	KITCHEN	5.00	350.00	\N	\N	[]	Popular	t	t	2026-10-28 03:24:03.671354	2026-10-28 03:24:03.671359	[]
2e4937a4-ebf5-4d29-a061-2d8b0fad1f5d	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	515923e2-9aad-4716-929e-c67fe871bdb0	Farmhouse Pizza	FPZ	Pizza topped with onion, capsicum, tomato and cheese.	https://commons.wikimedia.org/wiki/Special:FilePath/Rajma%20Red%20Kidney%20Bean%20dish%20India.jpg	VEG	KITCHEN	5.00	320.00	\N	\N	[]	Popular	t	t	2026-10-30 08:54:50.710719	2026-10-30 08:54:50.710723	[]
2ebd0355-4dcd-411c-9268-428c290421f6	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Peri Peri Fries	PPF	French fries tossed in peri peri seasoning.	https://commons.wikimedia.org/wiki/Special:FilePath/Matar%20paneer%20vegetarian%20North%20Indian%20dish.jpg	VEG	KITCHEN	5.00	130.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.757952	2026-10-30 08:54:50.757954	[]
30d7b062-255d-4121-8d05-2c40d67573e6	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	515923e2-9aad-4716-929e-c67fe871bdb0	BBQ Chicken Pizza	BQP	Pizza topped with BBQ chicken and onions.	https://commons.wikimedia.org/wiki/Special:FilePath/Cheese%20naan%2020260427%20-%2002.jpg	NON_VEG	KITCHEN	5.00	380.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.720494	2026-10-30 08:54:50.720496	[]
3267051e-99c8-4159-b45d-416bcf23b7d0	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Mint Chutney	MC	Fresh mint and coriander chutney.	https://commons.wikimedia.org/wiki/Special:FilePath/Full%20course%20Bengali%20Thali.jpg	VEG	KITCHEN	5.00	30.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.857126	2026-10-30 08:54:50.857128	[]
33522b30-465a-4ac6-b3a5-c32147ff8721	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Chicken Burger	CHB	Chicken patty burger with lettuce and sauce.	https://commons.wikimedia.org/wiki/Special:FilePath/LalMaans.JPG	NON_VEG	KITCHEN	5.00	180.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.747551	2026-10-30 08:54:50.747554	[]
368a3723-f468-4d62-81a4-ef0fbf420a1e	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Fish Curry	FC	Fish cooked in a traditional spiced gravy.	https://commons.wikimedia.org/wiki/Special:FilePath/Rajma%20Red%20Kidney%20Bean%20dish%20India.jpg	NON_VEG	KITCHEN	5.00	300.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.668491	2026-10-30 08:54:50.668492	[]
3699f8b9-701f-4cf1-a913-8a4c86afc6b3	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	515923e2-9aad-4716-929e-c67fe871bdb0	Mushroom Pizza	MUP	Pizza topped with mushrooms and cheese.	https://commons.wikimedia.org/wiki/Special:FilePath/Chicken%20Tikka%20Masala%20and%20Kadai%20Paneer.jpg	VEG	KITCHEN	5.00	300.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.717579	2026-10-30 08:54:50.717582	[]
3b6bb96c-f9c8-470b-91f9-f434ebed3531	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Chicken Tikka Masala	CTM	Grilled chicken tikka in rich masala gravy.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian%20dish.jpg	NON_VEG	KITCHEN	5.00	350.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.66219	2026-10-30 08:54:50.662191	[]
3eaa319f-aa67-4e2d-91aa-9b80330796d3	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	611f9af5-ed32-48f2-a036-752138508651	Afghani Chicken	AFC	Creamy, mildly spiced tandoori chicken.	https://commons.wikimedia.org/wiki/Special:FilePath/Cheese%20naan%2020260427%20-%2002.jpg	NON_VEG	TANDOOR	5.00	360.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.674475	2026-10-30 08:54:50.674476	[]
3f4a2dac-e0e6-4e09-8f37-1edca76e961b	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	6bdff183-3e2c-45c2-93eb-1460223d5212	Chicken Biryani	CB	Fragrant basmati rice cooked with spiced tender chicken	https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=500&auto=format&fit=crop&q=80	NON_VEG	KITCHEN	5.00	350.00	\N	\N	[]	Popular	t	t	2026-10-30 07:53:17.349887	2026-10-30 07:53:17.34989	[]
431bda68-c65d-4f1b-a052-9978cfbdac37	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	611f9af5-ed32-48f2-a036-752138508651	Reshmi Kebab	RK	Tender chicken kebabs with a creamy marinade.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian%20Omelette.jpg	NON_VEG	TANDOOR	5.00	300.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.677043	2026-10-30 08:54:50.677044	[]
4537f39f-bd66-4aae-9dfd-1ecda9eec79c	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Egg Roll	ER	Flaky paratha roll with egg filling.	https://commons.wikimedia.org/wiki/Special:FilePath/Masala%20dosa%202.jpg	EGG	KITCHEN	5.00	90.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.862456	2026-10-30 08:54:50.862462	[]
45d2de10-cbda-40c7-afa4-2ed3ab09ca04	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	916dd80d-ee58-4157-a4f8-d95faa491d08	Butter Roti	BR	Whole wheat roti finished with butter.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian%20food%20%289700779199%29.jpg	VEG	TANDOOR	5.00	35.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.633338	2026-10-30 08:54:50.633339	[]
461881b9-fc47-418e-a185-0284600887b3	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Masala Papad	MPD	Roasted papad topped with onion and tomato.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian%20cuisine%20from%20South%20india.jpg	VEG	KITCHEN	5.00	60.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.852081	2026-10-30 08:54:50.852085	[]
4e07ac14-b10c-4966-8981-ab863cb07f3e	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	611f9af5-ed32-48f2-a036-752138508651	Tandoori Chicken Half	TCH	Half chicken marinated and roasted in tandoor.	https://commons.wikimedia.org/wiki/Special:FilePath/Chicken%20Tikka%20Masala%20and%20Kadai%20Paneer.jpg	NON_VEG	TANDOOR	5.00	320.00	\N	\N	[]	Bestseller	t	t	2026-10-30 08:54:50.672225	2026-10-30 08:54:50.672226	[]
51cb07ac-d6be-43d0-9aa0-a061dbd521c1	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	515923e2-9aad-4716-929e-c67fe871bdb0	Paneer Tikka Pizza	PTP	Pizza topped with paneer tikka and peppers.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian-Food-wikicont.jpg	VEG	KITCHEN	5.00	340.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.714761	2026-10-30 08:54:50.714766	[]
53f8e7ca-2abc-43bc-bbcf-d5b8ba98adcd	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	515923e2-9aad-4716-929e-c67fe871bdb0	Double Cheese Pizza	DCP	Extra cheese pizza with mozzarella blend.	https://commons.wikimedia.org/wiki/Special:FilePath/Gobi%20manchurian.jpg	VEG	KITCHEN	5.00	310.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.721655	2026-10-30 08:54:50.721657	[]
58c86162-21b1-4ba6-b1e5-fc211bfcb187	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	55dd5528-072f-405a-bf33-d5997c0882b8	Hyderabadi Chicken Biryani	HCB	Hyderabadi-style chicken biryani with herbs.	https://commons.wikimedia.org/wiki/Special:FilePath/Pakora%20in%20India%20February%202013.jpg	NON_VEG	KITCHEN	5.00	350.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.628182	2026-10-30 08:54:50.628183	[]
5b8c3a28-4f2e-4b3b-91ff-168cdf66705c	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Butter Chicken	BC	Tandoori chicken in a creamy tomato gravy.	https://commons.wikimedia.org/wiki/Special:FilePath/Aloe%20vera%20halwa.jpg	NON_VEG	KITCHEN	5.00	360.00	\N	\N	[]	Bestseller	t	t	2026-10-30 08:54:50.659609	2026-10-30 08:54:50.659611	[]
5d53db73-f59f-468d-96cb-4bb531546c23	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	916dd80d-ee58-4157-a4f8-d95faa491d08	Butter Garlic Naan	BGN	Naan topped with butter and garlic.	https://commons.wikimedia.org/wiki/Special:FilePath/Full%20course%20Bengali%20Thali.jpg	VEG	TANDOOR	5.00	65.00	\N	\N	[]	Popular	t	t	2026-10-30 08:54:50.635895	2026-10-30 08:54:50.635896	[]
5ffa56b7-a3d3-42c9-8034-649ca82652d4	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Chicken Do Pyaza	CDP	Chicken cooked with generous onion and spices.	https://commons.wikimedia.org/wiki/Special:FilePath/Puri%20sabji.jpg	NON_VEG	KITCHEN	5.00	330.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.663587	2026-10-30 08:54:50.663588	[]
601f10b6-b817-4bd6-bd41-dad6d935612c	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	70ea9d9d-de77-4150-af88-735a0f94048a	Rasgulla	RSG	Soft cottage-cheese balls in light sugar syrup.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian%20Fast%20Food%20Chicken.jpg	VEG	DESSERT	5.00	50.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.727776	2026-10-30 08:54:50.72778	[]
6556befc-7cec-4ea4-86a7-ed34c761b2f9	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Chilli Chicken	CCN	Crispy chicken tossed in chilli-garlic sauce.	https://commons.wikimedia.org/wiki/Special:FilePath/Puri%20sabji.jpg	NON_VEG	KITCHEN	5.00	280.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.68913	2026-10-30 08:54:50.689132	[]
65fee749-ce5b-40b0-bd16-c45aa1b8e015	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	611f9af5-ed32-48f2-a036-752138508651	Veg Seekh Kebab	VSK	Mixed vegetable kebabs with aromatic spices.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian%20cuisine%20from%20South%20india.jpg	VEG	TANDOOR	5.00	220.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.68187	2026-10-30 08:54:50.681872	[]
6ece86d6-0c45-48b1-9b86-6dac52873565	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	611f9af5-ed32-48f2-a036-752138508651	Fish Tikka	FT	Boneless fish pieces grilled with spices.	https://commons.wikimedia.org/wiki/Special:FilePath/Pakora%20in%20India%20February%202013.jpg	NON_VEG	TANDOOR	5.00	340.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.678291	2026-10-30 08:54:50.678292	[]
73191f20-7651-4024-be94-763a98d50d81	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Boondi Raita	BRI	Yogurt mixed with boondi and roasted cumin.	https://commons.wikimedia.org/wiki/Special:FilePath/Aloe%20vera%20halwa.jpg	VEG	KITCHEN	5.00	80.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.855493	2026-10-30 08:54:50.855496	[]
76fe3839-7c94-44b7-b165-72e9d7dea606	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Kadai Chicken	KC	Chicken cooked with peppers and kadai masala.	https://commons.wikimedia.org/wiki/Special:FilePath/Full%20course%20Bengali%20Thali.jpg	NON_VEG	KITCHEN	5.00	340.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.660904	2026-10-30 08:54:50.660905	[]
7b059975-20eb-4c54-861e-fcf258de5a80	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	916dd80d-ee58-4157-a4f8-d95faa491d08	Missi Roti	MR	Traditional gram-flour and wheat roti.	https://commons.wikimedia.org/wiki/Special:FilePath/Fish%20Cutlet.PNG	VEG	TANDOOR	5.00	45.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.640775	2026-10-30 08:54:50.640776	[]
7bb96ec6-0178-44eb-915c-9bbbb8287088	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Boiled Eggs (2 pcs)	BE2	Two boiled eggs with seasoning.	https://commons.wikimedia.org/wiki/Special:FilePath/Rajma%20Red%20Kidney%20Bean%20dish%20India.jpg	EGG	KITCHEN	5.00	60.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.872692	2026-10-30 08:54:50.872696	[]
803aca6b-6140-43eb-846e-14f8b66a6662	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Paneer Butter Masala	PBM	Paneer cubes in a creamy tomato-butter gravy.	https://commons.wikimedia.org/wiki/Special:FilePath/Chicken%20Tikka%20Masala%20and%20Kadai%20Paneer.jpg	VEG	KITCHEN	5.00	290.00	\N	\N	[]	Bestseller	t	t	2026-10-30 08:54:50.647084	2026-10-30 08:54:50.647085	[]
80bc0d7d-be94-436b-9bc8-da91b6a60ebf	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	55dd5528-072f-405a-bf33-d5997c0882b8	Chicken Biryani	CB	Fragrant basmati rice cooked with spiced tender chicken	https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=500&auto=format&fit=crop&q=80	NON_VEG	KITCHEN	5.00	350.00	\N	\N	[]	Popular	t	t	2026-10-30 07:53:27.734896	2026-10-30 07:53:27.734899	[]
8206fcb4-c011-453f-826c-764544f2dec6	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Chicken Cheese Roll	CCR	Chicken roll with melted cheese.	https://commons.wikimedia.org/wiki/Special:FilePath/Fish%20Cutlet.PNG	NON_VEG	KITCHEN	5.00	200.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.864896	2026-10-30 08:54:50.864901	[]
829e2a26-f921-4918-8201-d0da34f69f48	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	916dd80d-ee58-4157-a4f8-d95faa491d08	Aloo Paratha	AP	Paratha stuffed with spiced mashed potato.	https://commons.wikimedia.org/wiki/Special:FilePath/Masala%20dosa%202.jpg	VEG	TANDOOR	5.00	90.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.639392	2026-10-30 08:54:50.639393	[]
82bac3e0-5944-4b05-a186-fe421410d437	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	611f9af5-ed32-48f2-a036-752138508651	Paneer Malai Tikka	PMT	Paneer cubes marinated in creamy spices.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian%20Fast%20Food%20Chicken.jpg	VEG	TANDOOR	5.00	280.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.679718	2026-10-30 08:54:50.67972	[]
831830cb-579a-4a15-9fa4-6e4d034fbada	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	515923e2-9aad-4716-929e-c67fe871bdb0	Margherita Pizza	MPZ	Classic pizza with tomato sauce and mozzarella.	https://commons.wikimedia.org/wiki/Special:FilePath/LalMaans.JPG	VEG	KITCHEN	5.00	220.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.707693	2026-10-30 08:54:50.707696	[]
835a8a85-7623-4ed3-ba66-49eeeecb616f	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Chicken Nuggets	CN	Crispy breaded chicken nuggets.	https://commons.wikimedia.org/wiki/Special:FilePath/Gobi%20manchurian.jpg	NON_VEG	KITCHEN	5.00	180.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.830013	2026-10-30 08:54:50.830019	[]
845d178e-615f-4efa-bcfa-a9a3e5c61d6e	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ae4e7bfb-647e-428a-bb0e-f4ad5bb212b6	Paneer Tikka	PT	Tender paneer cubes marinated in yogurt and spices roasted in clay tandoor	https://images.unsplash.com/photo-1567188040759-fb8a883dc6d8?w=500&auto=format&fit=crop&q=80	VEG	KITCHEN	5.00	250.00	\N	\N	[]	Popular	t	t	2026-10-30 07:53:17.35619	2026-10-30 07:53:17.356192	[]
856baaba-3ee7-4cb3-ae46-1d3af2d0f2db	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Matar Paneer	MP	Paneer and green peas in spiced gravy.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian%20Omelette.jpg	VEG	KITCHEN	5.00	260.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.652337	2026-10-30 08:54:50.652338	[]
85aacabd-f5c8-4539-8c46-625e3f4616fb	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	77d875a1-b251-4360-8e21-b6ba13b0f5e6	Gulab Jamun	GJ	Warm golden dumplings soaked in saffron cardamom sugar syrup	https://images.unsplash.com/photo-1605197161470-ff6552973719?w=500&auto=format&fit=crop&q=80	VEG	DESSERT	5.00	90.00	\N	\N	[]	Chef Special	t	t	2026-10-30 07:53:17.361186	2026-10-30 07:53:17.361187	[]
8749da7d-08be-4281-a224-d0adde84d363	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	916dd80d-ee58-4157-a4f8-d95faa491d08	Cheese Naan	CHN	Naan stuffed with melted cheese.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian%20dish.jpg	VEG	TANDOOR	5.00	90.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.637163	2026-10-30 08:54:50.637164	[]
8799a7d2-2179-4550-8d9f-edf0b463f9f4	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Chicken Fried Rice	CFR	Wok-fried rice with chicken and vegetables.	https://commons.wikimedia.org/wiki/Special:FilePath/Full%20course%20Bengali%20Thali.jpg	NON_VEG	KITCHEN	5.00	230.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.686031	2026-10-30 08:54:50.686032	[]
8899aec3-70bb-410f-b1d7-ba348f1ff579	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	916dd80d-ee58-4157-a4f8-d95faa491d08	Plain Naan	PN	Soft leavened naan baked in the tandoor.	https://commons.wikimedia.org/wiki/Special:FilePath/Aloe%20vera%20halwa.jpg	VEG	TANDOOR	5.00	40.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.634564	2026-10-30 08:54:50.634565	[]
88f3ef0e-8b0c-444a-a8dd-720902158d2b	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	55dd5528-072f-405a-bf33-d5997c0882b8	Veg Biryani	VB	Basmati rice cooked with seasonal vegetables.	https://commons.wikimedia.org/wiki/Special:FilePath/Matar%20paneer%20vegetarian%20North%20Indian%20dish.jpg	VEG	KITCHEN	5.00	240.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.622614	2026-10-30 08:54:50.622616	[]
897b359c-23a9-44d8-8759-d2f383253240	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	55dd5528-072f-405a-bf33-d5997c0882b8	Chicken Dum Biryani	CDB	Dum-cooked basmati rice with spiced chicken.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian%20cuisine-01.jpg	NON_VEG	KITCHEN	5.00	340.00	\N	\N	[]	Popular	t	t	2026-10-30 08:54:50.618525	2026-10-30 08:54:50.618527	[]
8a2a7019-6333-4b4e-a227-71df53f36e0c	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ae4e7bfb-647e-428a-bb0e-f4ad5bb212b6	Chicken Tikka	CT	Juicy boneless chicken marinated in tandoori spices and charred to perfection	https://images.unsplash.com/photo-1599488615731-7e5c2823ff28?w=500&auto=format&fit=crop&q=80	NON_VEG	KITCHEN	5.00	320.00	\N	\N	[]	Popular	t	t	2026-10-30 07:53:17.357492	2026-10-30 07:53:17.357493	[]
8b54594d-c71b-49be-8b47-47a338c5686b	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	611f9af5-ed32-48f2-a036-752138508651	Malai Chicken Tikka	MCT	Chicken tikka marinated with cream and cheese.	https://commons.wikimedia.org/wiki/Special:FilePath/Gobi%20manchurian.jpg	NON_VEG	TANDOOR	5.00	310.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.675788	2026-10-30 08:54:50.675789	[]
915e3401-2c34-478f-8361-04184327a75e	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	70ea9d9d-de77-4150-af88-735a0f94048a	Chocolate Ice Cream	CIC	Two scoops of chocolate ice cream.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian%20dish.jpg	VEG	DESSERT	5.00	90.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.738324	2026-10-30 08:54:50.738328	[]
96123dbc-9fc9-4820-bd6e-a824007f7063	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	611f9af5-ed32-48f2-a036-752138508651	Tandoori Chicken Full	TCF	Full chicken marinated and roasted in tandoor.	https://commons.wikimedia.org/wiki/Special:FilePath/Matar%20paneer%20vegetarian%20North%20Indian%20dish.jpg	NON_VEG	TANDOOR	5.00	590.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.673304	2026-10-30 08:54:50.673305	[]
9ab2cf1d-fe80-46de-ae09-34715643bcde	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	611f9af5-ed32-48f2-a036-752138508651	Chicken Seekh Kebab	CSK	Minced chicken kebabs roasted in the tandoor.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian-Food-wikicont.jpg	NON_VEG	TANDOOR	5.00	260.00	\N	\N	[]	Popular	t	t	2026-10-30 08:54:50.669796	2026-10-30 08:54:50.669799	[]
9ac2a753-e14c-461a-b951-6872f1b9f73f	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Mutton Kosha	MKH	Slow-cooked Bengali-style mutton kosha.	https://commons.wikimedia.org/wiki/Special:FilePath/Fish%20Cutlet.PNG	NON_VEG	KITCHEN	5.00	420.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.666136	2026-10-30 08:54:50.666137	[]
9c411216-a0e3-4674-ac3d-a625752d43c8	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Veg Manchurian	VMN	Vegetable balls tossed in tangy Manchurian sauce.	https://commons.wikimedia.org/wiki/Special:FilePath/Fish%20Cutlet.PNG	VEG	KITCHEN	5.00	220.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.694866	2026-10-30 08:54:50.694872	[]
a1b83d16-05df-4ca8-817a-3e3f8902219f	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	515923e2-9aad-4716-929e-c67fe871bdb0	Chizza	CHIZ	\N	https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQM-RGuluQNApMfwvrYk3Pr2HKPMaRX44N6RaDa2Bw8P8WK8yZmhZTP12Q0&s=10	NON_VEG	KITCHEN	5.00	100.00	\N	\N	[]	Popular	t	t	2026-11-07 07:04:50.960944	2026-11-07 07:04:50.960949	[]
a2ab9dc0-0149-4e51-8f29-f5ceb49e1008	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Shahi Paneer	SP	Paneer in a rich cashew and cream gravy.	https://commons.wikimedia.org/wiki/Special:FilePath/Matar%20paneer%20vegetarian%20North%20Indian%20dish.jpg	VEG	KITCHEN	5.00	300.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.648826	2026-10-30 08:54:50.648827	[]
a334365c-08f2-40f9-9f52-1ac1b08044f2	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	916dd80d-ee58-4157-a4f8-d95faa491d08	Lachha Paratha	LP	Flaky layered whole wheat paratha.	https://commons.wikimedia.org/wiki/Special:FilePath/Puri%20sabji.jpg	VEG	TANDOOR	5.00	55.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.638382	2026-10-30 08:54:50.638383	[]
a4229554-7f0d-4633-9052-68370036b049	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	bc866b06-43a7-47b6-885a-08f3ccd3af42	Butter Naan	BN	Traditional leavened flatbread brushed with fresh butter	https://images.unsplash.com/photo-1626777552726-4a6b54c97e46?w=500&auto=format&fit=crop&q=80	VEG	KITCHEN	5.00	45.00	\N	\N	[]	\N	t	t	2026-10-30 07:53:17.359727	2026-10-30 07:53:17.359729	[]
a60645b7-85ff-4305-9210-2f5cac5068b1	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Chicken Popcorn	CP	Bite-sized crispy chicken pieces.	https://commons.wikimedia.org/wiki/Special:FilePath/Cheese%20naan%2020260427%20-%2002.jpg	NON_VEG	KITCHEN	5.00	190.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.827124	2026-10-30 08:54:50.82713	[]
a70221df-0f7f-4193-9623-33669258b2cf	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Malai Kofta	MK	Soft vegetable-paneer kofta in creamy gravy.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian%20cuisine%20from%20South%20india.jpg	VEG	KITCHEN	5.00	290.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.657016	2026-10-30 08:54:50.657018	[]
a86df46f-3f80-42e6-a936-3d5b4ca665a7	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Aloo Gobi	AG	Potato and cauliflower cooked with spices.	https://commons.wikimedia.org/wiki/Special:FilePath/Fried%20Rice%20and%20Sweet%20%26%20Sour%20Stir%20fry.jpg	VEG	KITCHEN	5.00	210.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.656039	2026-10-30 08:54:50.65604	[]
aa4074a8-38e0-408b-b124-88d26d749040	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	55dd5528-072f-405a-bf33-d5997c0882b8	Mutton Biryani	MB	Aromatic basmati rice cooked with tender mutton.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian-Food-wikicont.jpg	NON_VEG	KITCHEN	5.00	420.00	\N	\N	[]	Bestseller	t	t	2026-10-30 08:54:50.615758	2026-10-30 08:54:50.615764	[]
ac557c68-c71c-4f61-bb7e-3770abfc0f44	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Chicken Curry	CC	Home-style chicken curry with Indian spices.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian%20food%20%289700779199%29.jpg	NON_VEG	KITCHEN	5.00	320.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.658295	2026-10-30 08:54:50.658296	[]
aca2f5e6-b533-4f62-97f6-127f43ee31f1	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	611f9af5-ed32-48f2-a036-752138508651	Paneer Tikka	PT	Tender paneer cubes marinated in yogurt and spices roasted in clay tandoor	https://www.indianveggiedelight.com/wp-content/uploads/2021/08/air-fryer-paneer-tikka-featured.jpg	VEG	KITCHEN	5.00	250.00	\N	\N	[]	Popular	t	t	2026-10-23 08:48:50.455397	2026-10-30 07:53:27.740996	[]
af0b510e-0570-41df-a285-17aa90ee8b90	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Dal Tadka	DT	Yellow lentils tempered with cumin and garlic.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian%20cuisine-01.jpg	VEG	KITCHEN	5.00	190.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.64581	2026-10-30 08:54:50.645811	[]
b08bda2a-5b05-497d-94d0-1e63a148130f	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	611f9af5-ed32-48f2-a036-752138508651	Chicken Tikka	CT	Juicy boneless chicken marinated in tandoori spices and charred to perfection	https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQcoLZJnTu-nsD3SsmYTlBPAslNVS5RTZ5pgNoV25LrLbfHPWYCcP1tcGnw3-9xfPG967DoWlMHXWyeI0yH4pvWk6Uulfs85s2rLTANCA&s=10	NON_VEG	KITCHEN	5.00	320.00	\N	\N	[]	Popular	t	t	2026-10-23 08:49:07.475857	2026-10-30 07:53:27.740998	[]
b091f9f6-8569-4d1e-9873-117ef6cd2f3d	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Veg Fried Rice	VFR	Wok-fried rice with seasonal vegetables.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian%20dish.jpg	VEG	KITCHEN	5.00	190.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.687244	2026-10-30 08:54:50.687245	[]
b162c9e0-6262-4585-927f-ab8fa05e7f0e	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Chicken Hakka Noodles	CHN	Stir-fried noodles with chicken and vegetables.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian%20food%20%289700779199%29.jpg	NON_VEG	KITCHEN	5.00	220.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.68323	2026-10-30 08:54:50.683231	[]
b1fbe566-b255-42d4-8d6b-034bc90a2454	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	515923e2-9aad-4716-929e-c67fe871bdb0	Pepperoni Style Chicken Pizza	PCP	Chicken-topped pizza with herbs and cheese.	https://commons.wikimedia.org/wiki/Special:FilePath/Matar%20paneer%20vegetarian%20North%20Indian%20dish.jpg	NON_VEG	KITCHEN	5.00	390.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.719211	2026-10-30 08:54:50.719215	[]
b64a8347-5e5c-433a-807c-6e42c2d77143	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	70ea9d9d-de77-4150-af88-735a0f94048a	Gulab Jamun	GJ	Warm golden dumplings soaked in saffron cardamom sugar syrup	https://images.unsplash.com/photo-1605197161470-ff6552973719?w=500&auto=format&fit=crop&q=80	VEG	DESSERT	5.00	90.00	\N	\N	[]	Chef Special	t	t	2026-10-30 07:53:27.745456	2026-10-30 07:53:27.745457	[]
bea260b2-addf-4be9-8391-1b063c559910	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Veg Hakka Noodles	VHN	Stir-fried noodles with vegetables and sauces.	https://commons.wikimedia.org/wiki/Special:FilePath/Aloe%20vera%20halwa.jpg	VEG	KITCHEN	5.00	180.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.684885	2026-10-30 08:54:50.684886	[]
c6604145-d85a-43aa-88dc-5a2cb500f0d5	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Palak Paneer	PP	Paneer cooked in smooth spinach gravy.	https://commons.wikimedia.org/wiki/Special:FilePath/Gobi%20manchurian.jpg	VEG	KITCHEN	5.00	270.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.650962	2026-10-30 08:54:50.650963	[]
c8223d29-a43d-4ddf-aeb9-4387cfa53703	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	55dd5528-072f-405a-bf33-d5997c0882b8	Jeera Rice	JR	Steamed rice tempered with cumin.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian%20Fast%20Food%20Chicken.jpg	VEG	KITCHEN	5.00	160.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.629587	2026-10-30 08:54:50.629588	[]
c8ff1d4d-4e60-4f5a-9e80-2802f0ea62fb	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Chicken Sandwich	CHS	Grilled sandwich with seasoned chicken filling.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian-Food-wikicont.jpg	NON_VEG	KITCHEN	5.00	160.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.752886	2026-10-30 08:54:50.752891	[]
cef36b2b-463c-43cf-a2d0-8d006bc89f48	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	70ea9d9d-de77-4150-af88-735a0f94048a	Moong Dal Halwa	MDH	Rich moong dal dessert with ghee and nuts.	https://commons.wikimedia.org/wiki/Special:FilePath/Fish%20Cutlet.PNG	VEG	DESSERT	5.00	120.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.74502	2026-10-30 08:54:50.745025	[]
d0ef236b-d008-4ef1-a766-5a0dd935d649	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	611f9af5-ed32-48f2-a036-752138508651	Mutton Seekh Kebab	MSK	Juicy minced mutton kebabs with herbs.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian%20cuisine-01.jpg	NON_VEG	TANDOOR	5.00	320.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.67106	2026-10-30 08:54:50.671061	[]
d336dcf2-474e-46aa-ae6d-45fba9a2c3f8	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Dal Makhani	DM	Slow-cooked black lentils finished with cream.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian-Food-wikicont.jpg	VEG	KITCHEN	5.00	240.00	\N	\N	[]	Popular	t	t	2026-10-30 08:54:50.644516	2026-10-30 08:54:50.644517	[]
d5e0b1e3-3e7e-4988-a271-49a17fa07e43	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Veg Burger	VBG	Vegetable patty burger with fresh salad.	https://commons.wikimedia.org/wiki/Special:FilePath/Rajma%20Red%20Kidney%20Bean%20dish%20India.jpg	VEG	KITCHEN	5.00	140.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.74953	2026-10-30 08:54:50.749534	[]
d646e1ab-9dc7-4783-800c-1feaaa380fa9	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Paneer Kathi Roll	PKR	Paratha roll filled with spiced paneer.	https://commons.wikimedia.org/wiki/Special:FilePath/Puri%20sabji.jpg	VEG	KITCHEN	5.00	160.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.860346	2026-10-30 08:54:50.860348	[]
e07d965f-d4ce-4853-a200-bcc03804ef25	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Mutton Rogan Josh	MRJ	Kashmiri-style mutton curry with aromatic spices.	https://commons.wikimedia.org/wiki/Special:FilePath/Masala%20dosa%202.jpg	NON_VEG	KITCHEN	5.00	430.00	\N	\N	[]	Chef Special	t	t	2026-10-30 08:54:50.664871	2026-10-30 08:54:50.664872	[]
e301aad4-103b-4be3-911a-c8e78ef1b9ba	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	70ea9d9d-de77-4150-af88-735a0f94048a	Fruit Custard	FCS	Seasonal fruits served with chilled custard.	https://commons.wikimedia.org/wiki/Special:FilePath/Puri%20sabji.jpg	VEG	DESSERT	5.00	100.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.73987	2026-10-30 08:54:50.739873	[]
e30444f0-2279-430b-ac85-0b305f82cc13	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	916dd80d-ee58-4157-a4f8-d95faa491d08	Tandoori Roti	TR	Whole wheat roti baked in the tandoor.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian%20cuisine%20from%20South%20india.jpg	VEG	TANDOOR	5.00	25.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.632102	2026-10-30 08:54:50.632103	[]
e953d7b5-00f5-417d-af90-0a435ca0f0ec	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Chicken Pakora	CPK	Crispy chicken fritters with spices.	https://commons.wikimedia.org/wiki/Special:FilePath/Fried%20Rice%20and%20Sweet%20%26%20Sour%20Stir%20fry.jpg	NON_VEG	KITCHEN	5.00	210.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.846959	2026-10-30 08:54:50.846963	[]
e9693570-88c9-49f5-9e17-275ebb437786	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	916dd80d-ee58-4157-a4f8-d95faa491d08	Kulcha	KUL	Soft leavened Indian flatbread.	https://commons.wikimedia.org/wiki/Special:FilePath/Rajma%20Red%20Kidney%20Bean%20dish%20India.jpg	VEG	TANDOOR	5.00	50.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.643284	2026-10-30 08:54:50.643285	[]
e96fa64f-1a95-44dd-a6ec-a794546646de	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	70ea9d9d-de77-4150-af88-735a0f94048a	Shahi Tukda	ST	Fried bread soaked in saffron milk.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian%20food%20%289700779199%29.jpg	VEG	DESSERT	5.00	110.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.73176	2026-10-30 08:54:50.731762	[]
e9ea58b0-805e-4769-84d1-742a8efc3e11	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Chicken Manchurian	CMN	Chicken pieces tossed in Manchurian sauce.	https://commons.wikimedia.org/wiki/Special:FilePath/Masala%20dosa%202.jpg	NON_VEG	KITCHEN	5.00	290.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.690751	2026-10-30 08:54:50.690756	[]
eae6baa7-0b0a-47cb-939f-4310dfff84c3	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	515923e2-9aad-4716-929e-c67fe871bdb0	Chicken Pizza	CP	Pizza	https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTH30Vo8J_om8aarfyU6myKpSvzS2gPHu5W4CA_2Fk5dQ&s=10	NON_VEG	KITCHEN	5.00	390.00	\N	\N	[]	Popular	t	t	2026-10-29 07:10:54.102982	2026-10-29 07:10:54.102989	[]
f0795cf8-ca3c-4024-ac0d-851e56665d34	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	70ea9d9d-de77-4150-af88-735a0f94048a	Vanilla Ice Cream	VIC	Two scoops of vanilla ice cream.	https://commons.wikimedia.org/wiki/Special:FilePath/Full%20course%20Bengali%20Thali.jpg	VEG	DESSERT	5.00	80.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.735972	2026-10-30 08:54:50.735978	[]
f2764d90-b767-4205-9fbb-ef255c823a09	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Egg Curry	EC	Boiled eggs in a spiced onion-tomato gravy.	https://commons.wikimedia.org/wiki/Special:FilePath/LalMaans.JPG	EGG	KITCHEN	5.00	190.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.667316	2026-10-30 08:54:50.667317	[]
f35c2219-9821-446a-8f0b-d70139196277	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	916dd80d-ee58-4157-a4f8-d95faa491d08	Butter Naan	BN	Traditional leavened flatbread brushed with fresh butter	https://images.unsplash.com/photo-1626777552726-4a6b54c97e46?w=500&auto=format&fit=crop&q=80	VEG	KITCHEN	5.00	45.00	\N	\N	[]	\N	t	t	2026-10-30 07:53:27.743932	2026-10-30 07:53:27.743935	[]
f3e6634e-5b78-4b9f-a388-85bf7d42f438	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Paneer Pakora	PPK	Paneer slices coated in spiced gram batter.	https://commons.wikimedia.org/wiki/Special:FilePath/Pakora%20in%20India%20February%202013.jpg	VEG	KITCHEN	5.00	170.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.837611	2026-10-30 08:54:50.837614	[]
fc41058f-4e87-4f04-89ed-61992727cb0d	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	55dd5528-072f-405a-bf33-d5997c0882b8	Paneer Biryani	PB	Spiced paneer and basmati rice cooked on dum.	https://commons.wikimedia.org/wiki/Special:FilePath/Cheese%20naan%2020260427%20-%2002.jpg	VEG	KITCHEN	5.00	280.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.623819	2026-10-30 08:54:50.623821	[]
fc66d4ec-9dd8-4c37-8926-611cff409d4d	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	55dd5528-072f-405a-bf33-d5997c0882b8	Mutton Handi Biryani	MHB	Rich handi-style mutton biryani.	https://commons.wikimedia.org/wiki/Special:FilePath/Gobi%20manchurian.jpg	NON_VEG	KITCHEN	5.00	450.00	\N	\N	[]	Chef Special	t	t	2026-10-30 08:54:50.625013	2026-10-30 08:54:50.625014	[]
fd9be05b-5183-4c3f-8c05-2bf4af7d6558	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	Green Salad	GS	Fresh cucumber, tomato, onion and lemon.	https://commons.wikimedia.org/wiki/Special:FilePath/Indian%20food%20%289700779199%29.jpg	VEG	KITCHEN	5.00	90.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.853972	2026-10-30 08:54:50.853976	[]
04dc21b6-20f5-4490-90bc-01f46d104913	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	70ea9d9d-de77-4150-af88-735a0f94048a	Gajar Ka Halwa	GKH	Carrot pudding cooked with milk and nuts.	https://commons.wikimedia.org/wiki/Special:FilePath/Masala%20dosa%202.jpg	VEG	DESSERT	5.00	110.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.741334	2026-11-30 04:33:30.863995	[]
066a2ef4-1973-482b-8aea-f318409733e2	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	2b055755-e2fe-4008-9f24-54809429cc0f	French Fries	FF	Crispy salted potato fries.	https://resbillback.naiyo24.com/api/restaurant/menu/image-proxy?url=https%3A%2F%2Fresbillback.naiyo24.com%2Fapi%2Frestaurant%2Fmenu%2Fimage-proxy%3Furl%3Dhttps%253A%252F%252Fcommons.wikimedia.org%252Fwiki%252FSpecial%253AFilePath%252FChicken%252520Tikka%252520Masala%252520and%252520Kadai%252520Paneer.jpg%253Fwidth%253D400	VEG	KITCHEN	5.00	100.00	\N	\N	[]	\N	t	t	2026-10-30 08:54:50.756587	2026-11-30 07:12:15.18657	[{"name": "Maayo", "price": 20, "is_available": true}]
\.


--
-- Data for Name: restaurant_modifier_groups; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.restaurant_modifier_groups (id, outlet_id, tenant_id, name, description, min_selection, max_selection, is_active, options, applicable_item_ids, created_at) FROM stdin;
\.


--
-- Data for Name: restaurant_order_lines; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.restaurant_order_lines (id, order_id, item_id, item_name, variant_name, prep_station, quantity, unit_price, modifier_price, discount_amount, tax_rate, tax_amount, line_total, selected_modifiers, special_instructions, kot_status, created_at) FROM stdin;
32358c4b-6a7e-41bc-ab82-87b54777db80	c7798e71-81d1-4c7f-8c57-b6d62ad98c9c	0aeccbef-2f4c-45f1-85e8-87bedae7fcfa	Veggie Delight Pizza	Standard	KITCHEN	1	280.00	0.00	0.00	5.00	14.00	294.00	[]	\N	SENT_TO_KITCHEN	2026-11-21 10:28:42.733646
36ebbba6-7d28-42a2-82e6-fce9f41d17e8	c7798e71-81d1-4c7f-8c57-b6d62ad98c9c	0c6b90a1-8da8-4478-9d05-d119625f74ba	Veg Grilled Sandwich	Standard	KITCHEN	1	130.00	0.00	0.00	5.00	6.50	136.50	[]	\N	SENT_TO_KITCHEN	2026-11-21 10:28:42.733651
7112313d-7d06-4ced-b339-32650a2a2577	c7798e71-81d1-4c7f-8c57-b6d62ad98c9c	066a2ef4-1973-482b-8aea-f318409733e2	French Fries	Standard	KITCHEN	1	100.00	0.00	0.00	5.00	5.00	105.00	[]	\N	SENT_TO_KITCHEN	2026-11-21 10:28:42.733635
7126bb94-6aa5-4a13-ba97-296af83e3eba	9ee122f7-4168-4b5b-96a1-d074bfcf8b63	096b621a-4d66-435e-af70-7151fc28b3ae	Kulfi	Standard	DESSERT	1	70.00	0.00	0.00	5.00	3.50	73.50	[]	\N	SENT_TO_KITCHEN	2026-11-21 10:30:40.75035
5cb24eac-0d23-4de0-9e3f-42d5bcb64f83	a12c1241-06c0-4a27-8e34-fbd76766cec2	0aeccbef-2f4c-45f1-85e8-87bedae7fcfa	Veggie Delight Pizza	Standard	KITCHEN	1	280.00	0.00	0.00	5.00	14.00	294.00	[]	\N	SENT_TO_KITCHEN	2026-11-21 10:31:10.254707
a268c9ae-3e5a-41aa-93b6-e54ddb7af5e6	295040ce-240b-47d4-bca1-4927c3b23cb3	096b621a-4d66-435e-af70-7151fc28b3ae	Kulfi	Standard	DESSERT	1	70.00	0.00	0.00	5.00	3.50	73.50	[]	\N	SENT_TO_KITCHEN	2026-11-23 10:51:14.895868
ecb41077-dff8-48be-b492-35097866d13b	295040ce-240b-47d4-bca1-4927c3b23cb3	04dc21b6-20f5-4490-90bc-01f46d104913	Gajar Ka Halwa	Standard	DESSERT	1	110.00	0.00	0.00	5.00	5.50	115.50	[]	\N	SENT_TO_KITCHEN	2026-11-23 10:51:14.89515
f3169407-1853-4ca2-9e4e-87cf49b46916	295040ce-240b-47d4-bca1-4927c3b23cb3	066a2ef4-1973-482b-8aea-f318409733e2	French Fries	Standard	KITCHEN	1	100.00	0.00	0.00	5.00	5.00	105.00	[]	\N	SENT_TO_KITCHEN	2026-11-23 10:51:14.89585
ff1fb3be-70d2-4236-82b9-0a3020d4b5c8	295040ce-240b-47d4-bca1-4927c3b23cb3	092161de-47ab-452d-a5ca-98c965f98043	Veg Pakora	Standard	KITCHEN	1	130.00	0.00	0.00	5.00	6.50	136.50	[]	\N	SENT_TO_KITCHEN	2026-11-23 10:51:14.895862
766c3346-2338-4115-ba90-d558645e6075	3bfcd589-a138-4535-a47d-0e2ba4df7c08	04dc21b6-20f5-4490-90bc-01f46d104913	Gajar Ka Halwa	Standard	DESSERT	1	110.00	0.00	0.00	5.00	5.50	115.50	[]	\N	CANCELLED	2026-11-21 10:33:09.04269
25e1aea0-01dc-42b2-b1b2-f79e2fd29dd6	2610c5a1-db11-46f9-83ae-c733adb06a4f	897b359c-23a9-44d8-8759-d2f383253240	Chicken Dum Biryani	Standard	KITCHEN	1	340.00	0.00	0.00	5.00	17.00	357.00	[]	\N	CANCELLED	2026-11-27 03:21:33.49297
4c549713-ab5e-4417-9991-e37a3349f681	2610c5a1-db11-46f9-83ae-c733adb06a4f	107972ea-8dc0-463f-a30a-f0d4ce17dee7	Egg Biryani	Standard	KITCHEN	1	220.00	0.00	0.00	5.00	11.00	231.00	[]	\N	CANCELLED	2026-11-27 03:21:33.49295
0f874202-cfd0-4ca8-b4ef-9b51d0e72055	fb39d9a2-4b31-47af-beef-21c6a51f4493	aa4074a8-38e0-408b-b124-88d26d749040	Mutton Biryani	Standard	KITCHEN	1	420.00	0.00	0.00	5.00	21.00	441.00	[]	\N	SENT_TO_KITCHEN	2026-11-27 11:04:51.212111
7127b796-8069-457f-b5d3-3b2d9b7f948e	20c2bd77-325a-4e3b-879f-3d7152b840f7	897b359c-23a9-44d8-8759-d2f383253240	Chicken Dum Biryani	Standard	KITCHEN	1	340.00	0.00	0.00	5.00	17.00	357.00	[]	\N	SENT_TO_KITCHEN	2026-11-27 11:06:41.664408
133efe21-35d5-4885-a82f-56746f4f8f86	b61f6382-5790-40c8-93b0-1dfea7e70878	fc66d4ec-9dd8-4c37-8926-611cff409d4d	Mutton Handi Biryani	Standard	KITCHEN	1	450.00	0.00	0.00	5.00	22.50	472.50	[]	\N	SERVED	2026-11-27 08:12:19.018614
64d3f1d6-49bb-4392-a42e-6573811a9d9e	b61f6382-5790-40c8-93b0-1dfea7e70878	fc41058f-4e87-4f04-89ed-61992727cb0d	Paneer Biryani	Standard	KITCHEN	1	280.00	0.00	0.00	5.00	14.00	294.00	[]	\N	SERVED	2026-11-27 08:12:19.018627
a59b62ad-1d03-4295-a535-f42e674a3c28	7965d622-f6b1-4069-901f-1170e118f001	3f4a2dac-e0e6-4e09-8f37-1edca76e961b	Chicken Biryani	Standard	KITCHEN	1	350.00	0.00	0.00	5.00	17.50	367.50	[]	\N	SERVED	2026-11-27 08:23:01.589722
9667296e-bca7-484e-b328-67e70fb5ef83	0003493f-b4dc-4608-b08f-bd12141d87c0	15c8b010-6789-4494-8cdf-14207bbdc8a4	Brownie with Ice Cream	Standard	DESSERT	1	180.00	0.00	0.00	5.00	9.00	189.00	[]	\N	SERVED	2026-11-27 08:35:10.532513
fee55d61-0d74-4edb-99a3-c75b96a94b4a	0003493f-b4dc-4608-b08f-bd12141d87c0	116ca729-7f91-425c-a8e2-6033c7dd0e63	Chocolate Brownie	Standard	DESSERT	1	120.00	0.00	0.00	5.00	6.00	126.00	[]	\N	SERVED	2026-11-27 08:35:10.532538
6714128c-c81c-49fc-b0b1-91d60e9edf80	2610c5a1-db11-46f9-83ae-c733adb06a4f	1d7bb351-950d-4af9-9781-052b31178e52	Chicken Tikka Biryani	Standard	KITCHEN	1	360.00	0.00	0.00	5.00	18.00	378.00	[]	\N	CANCELLED	2026-11-27 03:21:33.492977
7f701d93-5993-4ed8-a031-74f933d40194	2610c5a1-db11-46f9-83ae-c733adb06a4f	aa4074a8-38e0-408b-b124-88d26d749040	Mutton Biryani	Standard	KITCHEN	1	420.00	0.00	0.00	5.00	21.00	441.00	[]	\N	CANCELLED	2026-11-27 03:21:33.49299
b5bfdb7d-9a5b-4c6a-b56c-c240e4930740	2610c5a1-db11-46f9-83ae-c733adb06a4f	80bc0d7d-be94-436b-9bc8-da91b6a60ebf	Chicken Biryani	Standard	KITCHEN	1	350.00	0.00	0.00	5.00	17.50	367.50	[]	\N	CANCELLED	2026-11-27 03:21:33.492984
ea394e2e-8b76-4ab7-a9f2-eb76e0a8fdbf	57fb6df4-de6a-4cd1-bf02-1ba0d4a2cbe0	0f32be16-1565-4a9e-98fc-a1ec2c2d33e6	Plain Steamed Rice	Standard	KITCHEN	1	130.00	0.00	0.00	5.00	6.50	136.50	[]	\N	CANCELLED	2026-11-27 03:25:57.773027
b308f913-006f-4db7-9ecd-a2429f9ff796	0a560353-8042-4294-8019-cb64f9218ef6	a4229554-7f0d-4633-9052-68370036b049	Butter Naan	Standard	KITCHEN	1	45.00	0.00	0.00	5.00	2.25	47.25	[]	\N	CANCELLED	2026-11-27 03:54:42.634362
d2d2052e-ad0a-47ef-a8e9-53a955a81f12	0a560353-8042-4294-8019-cb64f9218ef6	3f4a2dac-e0e6-4e09-8f37-1edca76e961b	Chicken Biryani	Standard	KITCHEN	1	350.00	0.00	0.00	5.00	17.50	367.50	[]	\N	CANCELLED	2026-11-27 03:54:42.634373
3e1f8819-0cee-4040-8dd5-61832be47cb4	0a560353-8042-4294-8019-cb64f9218ef6	5d53db73-f59f-468d-96cb-4bb531546c23	Butter Garlic Naan	Standard	TANDOOR	1	65.00	0.00	0.00	5.00	3.25	68.25	[]	\N	CANCELLED	2026-11-27 03:54:42.634378
dd5da5e0-4436-4376-9f81-ad2cc591d284	0a560353-8042-4294-8019-cb64f9218ef6	45d2de10-cbda-40c7-afa4-2ed3ab09ca04	Butter Roti	Standard	TANDOOR	1	35.00	0.00	0.00	5.00	1.75	36.75	[]	\N	CANCELLED	2026-11-27 03:54:42.634382
edfd2837-ce27-4ca7-a85e-10b94d9afd23	0a560353-8042-4294-8019-cb64f9218ef6	e9693570-88c9-49f5-9e17-275ebb437786	Kulcha	Standard	TANDOOR	1	50.00	0.00	0.00	5.00	2.50	52.50	[]	\N	CANCELLED	2026-11-27 03:54:42.634386
80a56b81-0d1f-44b1-9260-9efb0bd3f600	0a560353-8042-4294-8019-cb64f9218ef6	0f32be16-1565-4a9e-98fc-a1ec2c2d33e6	Plain Steamed Rice	Standard	KITCHEN	1	130.00	0.00	0.00	5.00	6.50	136.50	[]	\N	CANCELLED	2026-11-27 03:55:51.307498
936777d5-04bf-4615-a788-503ea4eb61fd	0a560353-8042-4294-8019-cb64f9218ef6	88f3ef0e-8b0c-444a-a8dd-720902158d2b	Veg Biryani	Standard	KITCHEN	1	240.00	0.00	0.00	5.00	12.00	252.00	[]	\N	CANCELLED	2026-11-27 03:55:51.307502
9badc309-0ba9-4a83-8e2e-d3aa76154477	0a560353-8042-4294-8019-cb64f9218ef6	fc41058f-4e87-4f04-89ed-61992727cb0d	Paneer Biryani	Standard	KITCHEN	1	280.00	0.00	0.00	5.00	14.00	294.00	[]	\N	CANCELLED	2026-11-27 03:55:51.307473
187cc188-48c6-493e-99a2-7fbb7f8eadc3	2bb2f513-8cc5-4b13-b6d7-9a58e5c3f629	1d7bb351-950d-4af9-9781-052b31178e52	Chicken Tikka Biryani	Standard	KITCHEN	1	360.00	0.00	0.00	5.00	18.00	378.00	[]	\N	CANCELLED	2026-11-27 07:24:20.954904
7ee2ecf5-71c7-4f8b-859c-d1d0de072eb8	2bb2f513-8cc5-4b13-b6d7-9a58e5c3f629	897b359c-23a9-44d8-8759-d2f383253240	Chicken Dum Biryani	Standard	KITCHEN	1	340.00	0.00	0.00	5.00	17.00	357.00	[]	\N	CANCELLED	2026-11-27 07:24:20.954859
ca667c26-3a1a-4693-86b3-efba6d9f545a	2bb2f513-8cc5-4b13-b6d7-9a58e5c3f629	107972ea-8dc0-463f-a30a-f0d4ce17dee7	Egg Biryani	Standard	KITCHEN	1	220.00	0.00	0.00	5.00	11.00	231.00	[]	\N	CANCELLED	2026-11-27 07:24:20.954909
15724e15-a434-4b8c-aa48-16d3f6dadd93	6063d6d4-11ba-4fea-b0ad-682888dd5fac	1d7bb351-950d-4af9-9781-052b31178e52	Chicken Tikka Biryani	Standard	KITCHEN	1	360.00	0.00	0.00	5.00	18.00	378.00	[]	\N	CANCELLED	2026-11-27 07:38:22.529393
98cb3bcd-4273-4656-8fea-18d56e096375	6063d6d4-11ba-4fea-b0ad-682888dd5fac	897b359c-23a9-44d8-8759-d2f383253240	Chicken Dum Biryani	Standard	KITCHEN	1	340.00	0.00	0.00	5.00	17.00	357.00	[]	\N	CANCELLED	2026-11-27 07:38:22.529389
dc822190-3284-4168-8de8-1e56ecd4d134	6063d6d4-11ba-4fea-b0ad-682888dd5fac	80bc0d7d-be94-436b-9bc8-da91b6a60ebf	Chicken Biryani	Standard	KITCHEN	1	350.00	0.00	0.00	5.00	17.50	367.50	[]	\N	CANCELLED	2026-11-27 07:38:22.529356
4e4219ca-019b-4751-a174-effb02179758	550d85f8-6c01-4318-a464-d9f536123748	04dc21b6-20f5-4490-90bc-01f46d104913	Gajar Ka Halwa	Standard	DESSERT	1	110.00	0.00	0.00	5.00	5.50	115.50	[]	\N	CANCELLED	2026-11-27 07:05:57.410899
66dbc1bd-3bfd-4d01-a216-034a0aa0e126	594e218d-a4d0-4eb6-9261-3454824a1cd8	11aa0a34-c597-4cfd-8d3d-806ffca1082f	Roomali Roti	Standard	TANDOOR	4	35.00	0.00	0.00	5.00	7.00	147.00	[]	\N	CANCELLED	2026-11-27 07:11:44.231205
a7ec30be-e36c-48bb-927f-7956f3d13e66	594e218d-a4d0-4eb6-9261-3454824a1cd8	c8223d29-a43d-4ddf-aeb9-4387cfa53703	Jeera Rice	Standard	KITCHEN	2	160.00	0.00	0.00	5.00	16.00	336.00	[]	\N	CANCELLED	2026-11-27 07:13:17.142939
ad9557a8-ca9f-4d34-8713-f3c1648e6de1	594e218d-a4d0-4eb6-9261-3454824a1cd8	897b359c-23a9-44d8-8759-d2f383253240	Chicken Dum Biryani	Standard	KITCHEN	4	340.00	0.00	0.00	5.00	68.00	1428.00	[]	\N	CANCELLED	2026-11-27 07:11:44.231196
ebe03102-f732-4917-a848-e2df5dd53545	594e218d-a4d0-4eb6-9261-3454824a1cd8	80bc0d7d-be94-436b-9bc8-da91b6a60ebf	Chicken Biryani	Standard	KITCHEN	3	350.00	0.00	0.00	5.00	52.50	1102.50	[]	\N	CANCELLED	2026-11-27 07:11:44.231171
637c1312-b8a1-4009-b00a-143fcc85a5bc	0321a4dc-df48-4d7f-a156-7815d987f87e	80bc0d7d-be94-436b-9bc8-da91b6a60ebf	Chicken Biryani	Standard	KITCHEN	1	350.00	0.00	0.00	5.00	17.50	367.50	[]	\N	CANCELLED	2026-11-27 07:30:43.093294
2475fb0f-bead-4695-9dbe-6986547d42de	6063d6d4-11ba-4fea-b0ad-682888dd5fac	897b359c-23a9-44d8-8759-d2f383253240	Chicken Dum Biryani	Standard	KITCHEN	1	340.00	0.00	0.00	5.00	17.00	357.00	[]	\N	CANCELLED	2026-11-27 07:39:23.488882
7d85ae47-6ce8-481c-9068-4b0edd287cfe	6063d6d4-11ba-4fea-b0ad-682888dd5fac	a334365c-08f2-40f9-9f52-1ac1b08044f2	Lachha Paratha	Standard	TANDOOR	1	55.00	0.00	0.00	5.00	2.75	57.75	[]	\N	CANCELLED	2026-11-27 07:39:23.488895
10da3b09-982e-4612-9709-9219bb904d33	1553c52c-5d54-47f5-a57b-73e403ed102d	0f32be16-1565-4a9e-98fc-a1ec2c2d33e6	Plain Steamed Rice	Standard	KITCHEN	1	130.00	0.00	0.00	5.00	6.50	136.50	[]	\N	CANCELLED	2026-11-27 08:05:26.858447
24189b34-19bb-4526-b63e-37e22fb4556c	351421c4-d391-47ea-bc56-46de73e14279	3f4a2dac-e0e6-4e09-8f37-1edca76e961b	Chicken Biryani	Standard	KITCHEN	1	350.00	0.00	0.00	5.00	17.50	367.50	[]	\N	CANCELLED	2026-11-27 07:56:52.336728
f0c2c0e0-5e14-4bc6-9133-405de6e9a808	351421c4-d391-47ea-bc56-46de73e14279	\N	Thumbs Up	Standard	KITCHEN	2	40.00	0.00	0.00	5.00	4.00	84.00	null	\N	CANCELLED	2026-11-27 07:56:52.63085
16109abf-37a0-4a19-8a96-4596ea0b7eba	1553c52c-5d54-47f5-a57b-73e403ed102d	3f4a2dac-e0e6-4e09-8f37-1edca76e961b	Chicken Biryani	Standard	KITCHEN	1	350.00	0.00	0.00	5.00	17.50	367.50	[]	\N	CANCELLED	2026-11-27 08:05:26.85845
703deb3d-f6ac-43ef-ab9f-cff93c12b741	1553c52c-5d54-47f5-a57b-73e403ed102d	fc41058f-4e87-4f04-89ed-61992727cb0d	Paneer Biryani	Standard	KITCHEN	1	280.00	0.00	0.00	5.00	14.00	294.00	[]	\N	CANCELLED	2026-11-27 08:05:26.858438
ead52407-95fc-4ebb-9541-d5193503721f	20c2bd77-325a-4e3b-879f-3d7152b840f7	107972ea-8dc0-463f-a30a-f0d4ce17dee7	Egg Biryani	Standard	KITCHEN	2	220.00	0.00	0.00	5.00	22.00	462.00	[]	\N	SENT_TO_KITCHEN	2026-11-27 11:06:41.664524
3facb2a0-7c23-4a72-83f3-fc45720df240	a0c4ee5c-a119-48f1-97d4-44fb4d9cd135	fc41058f-4e87-4f04-89ed-61992727cb0d	Paneer Biryani	Standard	KITCHEN	1	280.00	0.00	0.00	5.00	14.00	294.00	[]	\N	SENT_TO_KITCHEN	2026-11-27 11:08:51.352977
a1b16b00-4452-4f26-884c-6cbb905e0d7c	a0c4ee5c-a119-48f1-97d4-44fb4d9cd135	80bc0d7d-be94-436b-9bc8-da91b6a60ebf	Chicken Biryani	Standard	KITCHEN	1	350.00	0.00	0.00	5.00	17.50	367.50	[]	\N	SENT_TO_KITCHEN	2026-11-27 11:08:51.352936
52ae773c-36dd-4b0c-95f8-b841a2b5bae0	48a9e262-2682-415c-97db-f474fd09c535	80bc0d7d-be94-436b-9bc8-da91b6a60ebf	Chicken Biryani	Standard	KITCHEN	2	350.00	0.00	0.00	5.00	35.00	735.00	[]	\N	SENT_TO_KITCHEN	2026-11-27 11:08:51.410514
76fa313f-1a02-4604-8da9-600eb8725636	48a9e262-2682-415c-97db-f474fd09c535	897b359c-23a9-44d8-8759-d2f383253240	Chicken Dum Biryani	Standard	KITCHEN	1	340.00	0.00	0.00	5.00	17.00	357.00	[]	\N	SENT_TO_KITCHEN	2026-11-27 11:08:51.418258
a01f2256-748f-4ecc-b2bc-c34d445f4506	a0c4ee5c-a119-48f1-97d4-44fb4d9cd135	116ca729-7f91-425c-a8e2-6033c7dd0e63	Chocolate Brownie	Standard	DESSERT	1	120.00	0.00	0.00	5.00	6.00	126.00	[]	\N	SENT_TO_KITCHEN	2026-11-27 11:08:51.352969
d7e2dbf6-990c-4228-bb90-0d1d556e3042	a0c4ee5c-a119-48f1-97d4-44fb4d9cd135	15c8b010-6789-4494-8cdf-14207bbdc8a4	Brownie with Ice Cream	Standard	DESSERT	1	180.00	0.00	0.00	5.00	9.00	189.00	[]	\N	SENT_TO_KITCHEN	2026-11-27 11:08:51.352964
0593ac18-bcca-43a9-9df0-16b32d65200f	a0c4ee5c-a119-48f1-97d4-44fb4d9cd135	45d2de10-cbda-40c7-afa4-2ed3ab09ca04	Butter Roti	Standard	TANDOOR	1	35.00	0.00	0.00	5.00	1.75	36.75	[]	\N	SENT_TO_KITCHEN	2026-11-27 11:08:51.352973
1d66ce38-2db5-43c8-9f83-eec8332caba7	af28548b-62a7-4425-baac-58900fb31e31	16da8678-c849-4f54-8e08-9137e54fb85e	Chicken Shawarma Roll	Standard	KITCHEN	1	180.00	0.00	0.00	5.00	9.00	189.00	[]	\N	SENT_TO_KITCHEN	2026-11-28 10:36:10.557702
4de0b795-e758-4cf0-92c5-1dc253c6cd48	af28548b-62a7-4425-baac-58900fb31e31	1d7bb351-950d-4af9-9781-052b31178e52	Chicken Tikka Biryani	Standard	KITCHEN	1	360.00	0.00	0.00	5.00	18.00	378.00	[]	\N	SENT_TO_KITCHEN	2026-11-28 10:36:10.557706
cbd602f8-12bb-41b9-add5-835f1323eb0c	af28548b-62a7-4425-baac-58900fb31e31	092161de-47ab-452d-a5ca-98c965f98043	Veg Pakora	Standard	KITCHEN	1	130.00	0.00	0.00	5.00	6.50	136.50	[]	\N	SENT_TO_KITCHEN	2026-11-28 10:36:10.557689
69012557-d683-4695-b54f-af145be5cd31	af28548b-62a7-4425-baac-58900fb31e31	096b621a-4d66-435e-af70-7151fc28b3ae	Kulfi	Standard	DESSERT	1	70.00	0.00	0.00	5.00	3.50	73.50	[]	\N	SENT_TO_KITCHEN	2026-11-28 10:36:10.557698
41e6da8b-1503-4523-85d5-33e9d4e8a118	826c27b5-279a-4f12-a0a0-b3b1b2a73171	51cb07ac-d6be-43d0-9aa0-a061dbd521c1	Paneer Tikka Pizza	Standard	KITCHEN	1	340.00	0.00	0.00	5.00	17.00	357.00	[]	\N	PENDING_SEND	2026-11-28 10:36:17.075661
6f8a4521-fe61-4191-9013-d9cd05e53153	826c27b5-279a-4f12-a0a0-b3b1b2a73171	85aacabd-f5c8-4539-8c46-625e3f4616fb	Gulab Jamun	Standard	DESSERT	1	90.00	0.00	0.00	5.00	4.50	94.50	[]	\N	PENDING_SEND	2026-11-28 10:36:17.075668
6f7c9862-5bf2-4a4b-b259-9647aa880c4e	826c27b5-279a-4f12-a0a0-b3b1b2a73171	04dc21b6-20f5-4490-90bc-01f46d104913	Gajar Ka Halwa	Standard	DESSERT	1	110.00	0.00	0.00	5.00	5.50	115.50	[]	\N	PENDING_SEND	2026-11-28 10:36:17.075671
13b95c2e-86f0-461e-84c7-d8de3818b58c	61ec0c79-a657-4279-a63a-bc7566b58a36	80bc0d7d-be94-436b-9bc8-da91b6a60ebf	Chicken Biryani	Standard	KITCHEN	1	350.00	0.00	0.00	5.00	17.50	367.50	[]	\N	PENDING_SEND	2026-11-28 10:37:21.994913
140feefe-49c2-472a-a20e-e23b8df00610	63615701-9b21-4342-9e6b-88697e0c6f5d	aa4074a8-38e0-408b-b124-88d26d749040	Mutton Biryani	Standard	KITCHEN	1	420.00	0.00	0.00	5.00	21.00	441.00	[]	\N	SERVED	2026-11-28 10:36:31.010115
df13193f-7c11-499c-ae38-00098ac8301c	63615701-9b21-4342-9e6b-88697e0c6f5d	15c8b010-6789-4494-8cdf-14207bbdc8a4	Brownie with Ice Cream	Standard	DESSERT	1	180.00	0.00	0.00	5.00	9.00	189.00	[]	\N	SERVED	2026-11-28 10:36:31.010106
12cb0260-3ad9-4fbe-b725-208f3628dff2	7168d1c3-f476-40c1-b9e1-0a26036b585e	897b359c-23a9-44d8-8759-d2f383253240	Chicken Dum Biryani	Standard	KITCHEN	1	340.00	0.00	0.00	5.00	17.00	357.00	[]	\N	SERVED	2026-11-28 10:37:27.353314
120118b0-2a90-4588-a076-938097f2d007	23c95f57-bd1e-4fd1-b002-e5a15a8c2998	80bc0d7d-be94-436b-9bc8-da91b6a60ebf	Chicken Biryani	Standard	KITCHEN	1	350.00	0.00	0.00	5.00	17.50	367.50	[]	\N	SENT_TO_KITCHEN	2026-11-28 11:43:36.020321
670aba57-139e-4895-a9ec-979e8e388211	f9738202-6ca8-4b10-8980-4be5a497d8b7	897b359c-23a9-44d8-8759-d2f383253240	Chicken Dum Biryani	Standard	KITCHEN	1	340.00	0.00	0.00	5.00	17.00	357.00	[]	\N	SERVED	2026-11-28 11:42:44.845929
cd0453f2-7cbc-48e6-9bed-60009a5176f7	f9738202-6ca8-4b10-8980-4be5a497d8b7	80bc0d7d-be94-436b-9bc8-da91b6a60ebf	Chicken Biryani	Standard	KITCHEN	1	350.00	0.00	0.00	5.00	17.50	367.50	[]	\N	SERVED	2026-11-28 11:42:44.845918
66c1b63f-9c7a-4398-b710-9f0c7431a8df	b064153c-d8f5-495f-9857-4c9d1f0e6912	897b359c-23a9-44d8-8759-d2f383253240	Chicken Dum Biryani	Standard	KITCHEN	1	340.00	0.00	0.00	5.00	17.00	357.00	[]	\N	SENT_TO_KITCHEN	2026-11-28 11:45:01.270386
e032fb9d-e05a-489f-a0fe-52d9d5b51269	97f55c4f-074a-4804-8423-edb53b0ce5bf	04dc21b6-20f5-4490-90bc-01f46d104913	Gajar Ka Halwa	Standard	DESSERT	1	110.00	0.00	0.00	5.00	5.50	115.50	[]	\N	SENT_TO_KITCHEN	2026-11-30 04:40:43.976405
9e1f724d-94f9-4e32-bcdb-5423bc0bbb92	367e2ea5-100a-4008-ac90-09147a9f3b16	110a3f4b-f781-4fcc-b024-78826df2ead5	Chana Masala	Standard	KITCHEN	1	200.00	0.00	0.00	5.00	10.00	210.00	[]	\N	SENT_TO_KITCHEN	2026-11-30 04:47:27.936614
f2e5cc9c-4761-4918-ac44-8f2533c57af0	003d152e-95d8-4c26-be95-53253cf49db6	096b621a-4d66-435e-af70-7151fc28b3ae	Kulfi	Standard	DESSERT	1	70.00	0.00	0.00	5.00	3.50	73.50	[]	\N	SENT_TO_KITCHEN	2026-11-30 04:47:38.265799
306911ce-0229-4bc8-9c38-bdec776a7291	8431ebde-25bd-44a5-b8dd-ed20623832b1	066a2ef4-1973-482b-8aea-f318409733e2	French Fries	Standard	KITCHEN	1	100.00	0.00	0.00	5.00	5.00	105.00	[]	\N	CANCELLED	2026-11-30 08:15:59.65424
30bc74e1-d54d-40e6-b650-7ecab35205eb	b6096d59-604f-43e5-96a5-3170cffe030e	066a2ef4-1973-482b-8aea-f318409733e2	French Fries	Standard	KITCHEN	1	100.00	0.00	0.00	5.00	5.00	105.00	[]	\N	CANCELLED	2026-11-30 08:16:52.607549
bec8b4af-9425-4faf-9f47-d005f970bfad	bb06300b-4028-4d5c-9b7b-a780045eeb69	066a2ef4-1973-482b-8aea-f318409733e2	French Fries	Standard	KITCHEN	1	100.00	0.00	0.00	5.00	5.00	105.00	[]	\N	SENT_TO_KITCHEN	2026-11-30 08:26:19.999347
b5d96fee-4704-4dfe-bf7a-74fa1f24eb42	9788c529-8648-4cbb-931e-5e63db0e58c6	066a2ef4-1973-482b-8aea-f318409733e2	French Fries	Standard	KITCHEN	1	100.00	0.00	0.00	5.00	5.00	105.00	[]	\N	CANCELLED	2026-11-30 04:32:06.298081
06dd7f58-6f33-4a9e-940f-145a7874bc44	8b52a374-fa73-4833-953e-a927f5e7a59e	066a2ef4-1973-482b-8aea-f318409733e2	French Fries	Standard	KITCHEN	1	100.00	0.00	0.00	5.00	5.00	105.00	[]	\N	SENT_TO_KITCHEN	2026-11-30 09:16:25.829909
007663bd-1eb6-40f3-be06-4e66b689565f	a80b4719-f369-402a-934b-23cc29955399	0c6b90a1-8da8-4478-9d05-d119625f74ba	Veg Grilled Sandwich	Standard	KITCHEN	1	130.00	0.00	0.00	5.00	6.50	136.50	[]	\N	SENT_TO_KITCHEN	2026-11-30 09:25:25.97675
70c77bc1-cc35-4005-9757-372cb763c06e	a80b4719-f369-402a-934b-23cc29955399	0eb2e715-d383-4feb-bb1d-3014adea9277	Kadai Paneer	Standard	KITCHEN	1	280.00	0.00	0.00	5.00	14.00	294.00	[]	\N	SENT_TO_KITCHEN	2026-11-30 09:25:25.976735
ef462d0a-6b65-4952-a73a-c05f697e8a15	a80b4719-f369-402a-934b-23cc29955399	0aeccbef-2f4c-45f1-85e8-87bedae7fcfa	Veggie Delight Pizza	Standard	KITCHEN	1	280.00	0.00	0.00	5.00	14.00	294.00	[]	\N	SENT_TO_KITCHEN	2026-11-30 09:25:25.976756
01b7bc08-3568-4e70-9382-ad380a4ed6a1	db369ff8-161f-4226-839d-c67635bfe602	1d7bb351-950d-4af9-9781-052b31178e52	Chicken Tikka Biryani	Standard	KITCHEN	1	360.00	0.00	0.00	5.00	18.00	378.00	[]	\N	CANCELLED	2026-11-30 10:55:35.677683
030d6a43-5404-4a9e-b9eb-a57e2c179bf8	8b9ac5d1-e6d4-4ae6-a8d9-342c16157a67	0aeccbef-2f4c-45f1-85e8-87bedae7fcfa	Veggie Delight Pizza	Standard	KITCHEN	1	280.00	0.00	0.00	5.00	14.00	294.00	[]	\N	CANCELLED	2026-11-30 12:15:17.580195
4ca6998f-b7b0-49ce-8220-3c38309b1382	b81cc4ef-5fc8-4eb4-af1a-1c59408dbd54	80bc0d7d-be94-436b-9bc8-da91b6a60ebf	Chicken Biryani	Standard	KITCHEN	1	350.00	0.00	0.00	5.00	17.50	367.50	[]	\N	SENT_TO_KITCHEN	2026-11-30 13:15:37.443729
e8d138ff-7dc3-4837-ad26-8074f00a18cc	b81cc4ef-5fc8-4eb4-af1a-1c59408dbd54	066a2ef4-1973-482b-8aea-f318409733e2	French Fries	Standard	KITCHEN	1	100.00	20.00	0.00	5.00	6.00	126.00	[{"id": "00000000-0000-0000-0000-000000000000", "name": "Maayo", "price": 20.0}]	\N	SENT_TO_KITCHEN	2026-11-30 13:15:37.443743
7c4a04e9-19a1-4fea-9dd2-9e66b4f4850f	92297b2e-d413-4bdb-8ea9-c965e61e228f	1d7bb351-950d-4af9-9781-052b31178e52	Chicken Tikka Biryani	Standard	KITCHEN	1	360.00	0.00	0.00	5.00	18.00	378.00	[]	\N	SENT_TO_KITCHEN	2026-11-30 13:18:34.618996
d084c823-d456-488a-88d1-2110b0165846	92297b2e-d413-4bdb-8ea9-c965e61e228f	80bc0d7d-be94-436b-9bc8-da91b6a60ebf	Chicken Biryani	Standard	KITCHEN	1	350.00	0.00	0.00	5.00	17.50	367.50	[]	\N	SENT_TO_KITCHEN	2026-11-30 13:18:34.707579
0731aff8-9030-4824-a3de-2164a2a1385c	3fc6fce7-7eb0-45a5-b4e8-176c4f82d02b	0eb2e715-d383-4feb-bb1d-3014adea9277	Kadai Paneer	Standard	KITCHEN	1	280.00	0.00	0.00	5.00	14.00	294.00	[]	\N	SENT_TO_KITCHEN	2026-12-01 10:34:43.067891
7f2c0f0e-03a2-4346-a4b7-0d691b1607e9	3fc6fce7-7eb0-45a5-b4e8-176c4f82d02b	107972ea-8dc0-463f-a30a-f0d4ce17dee7	Egg Biryani	Standard	KITCHEN	1	220.00	0.00	0.00	5.00	11.00	231.00	[]	\N	SENT_TO_KITCHEN	2026-12-01 10:34:43.067911
4a740c9a-99eb-43b4-a761-a02e77001996	26e12701-0103-4d46-bd94-7678a0424ed7	0eb2e715-d383-4feb-bb1d-3014adea9277	Kadai Paneer	Standard	KITCHEN	1	280.00	0.00	0.00	5.00	14.00	294.00	[]	\N	SENT_TO_KITCHEN	2026-12-01 10:34:58.543652
84a465a6-e52f-413c-915b-561eb7b7d9aa	26e12701-0103-4d46-bd94-7678a0424ed7	107972ea-8dc0-463f-a30a-f0d4ce17dee7	Egg Biryani	Standard	KITCHEN	1	220.00	0.00	0.00	5.00	11.00	231.00	[]	\N	SENT_TO_KITCHEN	2026-12-01 10:34:58.543667
52c574a6-f94a-41bf-8eef-a090f55ab6f0	bd4d1c37-be41-4498-849d-3ba5893c6d81	0eb2e715-d383-4feb-bb1d-3014adea9277	Kadai Paneer	Standard	KITCHEN	1	280.00	0.00	0.00	5.00	14.00	294.00	[]	\N	SENT_TO_KITCHEN	2026-12-01 10:35:12.815127
6c66ee1f-d059-434f-ab4e-90c9f5c4173e	bd4d1c37-be41-4498-849d-3ba5893c6d81	107972ea-8dc0-463f-a30a-f0d4ce17dee7	Egg Biryani	Standard	KITCHEN	1	220.00	0.00	0.00	5.00	11.00	231.00	[]	\N	SENT_TO_KITCHEN	2026-12-01 10:35:12.815138
3a108eea-636f-43dd-9946-af056cb35b26	b2469b4e-cca6-435f-a3ce-19b899ab0d15	0aeccbef-2f4c-45f1-85e8-87bedae7fcfa	Veggie Delight Pizza	Standard	KITCHEN	1	280.00	0.00	0.00	5.00	14.00	294.00	[]	\N	SENT_TO_KITCHEN	2026-12-02 03:11:31.592079
b72d6da6-6dca-404c-be80-65a98045cb63	b2469b4e-cca6-435f-a3ce-19b899ab0d15	0f32be16-1565-4a9e-98fc-a1ec2c2d33e6	Plain Steamed Rice	Standard	KITCHEN	1	130.00	0.00	0.00	5.00	6.50	136.50	[]	\N	SENT_TO_KITCHEN	2026-12-02 03:11:31.592099
e0068e26-a6c4-4076-b7b1-5c1a6c5337cb	b2469b4e-cca6-435f-a3ce-19b899ab0d15	0c6b90a1-8da8-4478-9d05-d119625f74ba	Veg Grilled Sandwich	Standard	KITCHEN	1	130.00	0.00	0.00	5.00	6.50	136.50	[]	\N	SENT_TO_KITCHEN	2026-12-02 03:11:31.592093
0e83a0b7-81cf-4845-899d-1066e9e7877b	2b63c741-325d-4bc4-ab59-21e3d281a122	0c6b90a1-8da8-4478-9d05-d119625f74ba	Veg Grilled Sandwich	Standard	KITCHEN	1	130.00	0.00	0.00	5.00	6.50	136.50	[]	\N	SENT_TO_KITCHEN	2026-12-02 03:12:30.682684
3a0dda67-326f-419c-83d1-2e4905b9ac09	2b63c741-325d-4bc4-ab59-21e3d281a122	0aeccbef-2f4c-45f1-85e8-87bedae7fcfa	Veggie Delight Pizza	Standard	KITCHEN	1	280.00	0.00	0.00	5.00	14.00	294.00	[]	\N	SENT_TO_KITCHEN	2026-12-02 03:12:30.682666
ffb31671-caa4-4734-b333-f25257163db7	2b63c741-325d-4bc4-ab59-21e3d281a122	0f32be16-1565-4a9e-98fc-a1ec2c2d33e6	Plain Steamed Rice	Standard	KITCHEN	1	130.00	0.00	0.00	5.00	6.50	136.50	[]	\N	SENT_TO_KITCHEN	2026-12-02 03:12:30.682689
278128ed-de55-44c1-bb29-e899c4ce6696	cc9623d8-033b-4cd1-bc92-641144fb4710	110a3f4b-f781-4fcc-b024-78826df2ead5	Chana Masala	Standard	KITCHEN	1	200.00	0.00	0.00	5.00	10.00	210.00	[]	\N	SENT_TO_KITCHEN	2026-12-02 07:08:34.632673
40e4657c-1dc7-41d4-b5da-5eb519e45b9c	cc9623d8-033b-4cd1-bc92-641144fb4710	0eb2e715-d383-4feb-bb1d-3014adea9277	Kadai Paneer	Standard	KITCHEN	1	280.00	0.00	0.00	5.00	14.00	294.00	[]	\N	SENT_TO_KITCHEN	2026-12-02 07:08:34.632669
68a684f4-b95e-4f12-9ebb-0fa1d0ca1098	cc9623d8-033b-4cd1-bc92-641144fb4710	107972ea-8dc0-463f-a30a-f0d4ce17dee7	Egg Biryani	Standard	KITCHEN	1	220.00	0.00	0.00	5.00	11.00	231.00	[]	\N	SENT_TO_KITCHEN	2026-12-02 07:08:34.632677
c59287cc-70bf-4cdf-918c-badf63640820	cc9623d8-033b-4cd1-bc92-641144fb4710	0f32be16-1565-4a9e-98fc-a1ec2c2d33e6	Plain Steamed Rice	Standard	KITCHEN	2	130.00	0.00	0.00	5.00	13.00	273.00	[]	\N	SENT_TO_KITCHEN	2026-12-02 07:08:34.632658
d48fde83-1a4c-467b-960d-d261f5b3946b	cc9623d8-033b-4cd1-bc92-641144fb4710	1011fbd4-ef91-48af-b407-e541c4d6f7bd	Mix Veg Curry	Standard	KITCHEN	1	220.00	0.00	0.00	5.00	11.00	231.00	[]	\N	SENT_TO_KITCHEN	2026-12-02 07:08:34.632681
e3533b01-5f5c-4f7c-a68b-8078b7d99b9e	cc9623d8-033b-4cd1-bc92-641144fb4710	0c6b90a1-8da8-4478-9d05-d119625f74ba	Veg Grilled Sandwich	Standard	KITCHEN	1	130.00	0.00	0.00	5.00	6.50	136.50	[]	\N	SENT_TO_KITCHEN	2026-12-02 07:08:34.632686
2d31a751-88cc-439d-867c-9e55250a382b	cc9623d8-033b-4cd1-bc92-641144fb4710	096b621a-4d66-435e-af70-7151fc28b3ae	Kulfi	Standard	DESSERT	1	70.00	0.00	0.00	5.00	3.50	73.50	[]	\N	SENT_TO_KITCHEN	2026-12-02 07:08:34.63269
40241922-206c-48df-8184-b46d60ee5452	cc9623d8-033b-4cd1-bc92-641144fb4710	12acb8a9-4f9d-404c-854a-9861cb973662	Kheer	Standard	DESSERT	1	80.00	0.00	0.00	5.00	4.00	84.00	[]	\N	SENT_TO_KITCHEN	2026-12-02 07:08:34.632694
\.


--
-- Data for Name: restaurant_orders; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.restaurant_orders (id, outlet_id, tenant_id, order_number, order_type, status, table_id, customer_id, customer_name, customer_phone, waiter_id, shift_id, subtotal, discount_amount, discount_reason, tax_amount, rounding_adjustment, grand_total, paid_amount, payment_method, notes, version, idempotency_key, created_at, updated_at) FROM stdin;
b61f6382-5790-40c8-93b0-1dfea7e70878	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261127-0011	DINE_IN	COMPLETED	368efc3e-1535-45a8-858b-b49baef8a0b6	905a8539-5de5-4025-a926-d19e48c3b6b1	Raj Biswas	9331694536	\N	\N	730.00	0.00	\N	36.50	0.00	766.50	766.50	UPI	\N	12	\N	2026-11-27 13:42:18.945173	2026-11-27 14:06:33.086983
0003493f-b4dc-4608-b08f-bd12141d87c0	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261127-0013	DINE_IN	COMPLETED	7c2c487a-8d08-4cc3-b748-175614637cda	8c58bbeb-7849-4208-b859-53a154eefaf4	Priyanka	9632587418	\N	\N	300.00	0.00	\N	15.00	0.00	315.00	315.00	UPI	\N	5	\N	2026-11-27 14:05:10.31973	2026-11-27 14:06:46.050925
57fb6df4-de6a-4cd1-bf02-1ba0d4a2cbe0	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261127-0002	DINE_IN	CANCELLED	552fb9ae-a488-4e30-af1c-54f157323043	\N	Dine-in Guest	\N	\N	\N	130.00	0.00	\N	6.50	0.00	136.50	136.50	UPI	\N	14	\N	2026-11-27 08:55:57.701064	2026-11-27 12:44:44.725011
c7798e71-81d1-4c7f-8c57-b6d62ad98c9c	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261121-0001	TAKEAWAY	SERVED	\N	\N	\N	\N	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	510.00	0.00	\N	25.50	0.00	535.50	535.50	UPI	\N	6	\N	2026-11-21 15:58:42.635834	2026-11-21 15:59:23.228884
fb39d9a2-4b31-47af-beef-21c6a51f4493	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261127-0014	DINE_IN	COMPLETED	368efc3e-1535-45a8-858b-b49baef8a0b6	bce376e4-bb8d-4602-9f78-58b99b6cef55	Sayar Ram	9638527418	\N	\N	420.00	0.00	\N	21.00	0.00	441.00	441.00	UPI	\N	6	\N	2026-11-27 16:34:51.151782	2026-11-27 16:35:51.539965
97f55c4f-074a-4804-8423-edb53b0ce5bf	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261130-0002	DINE_IN	COMPLETED	7da3ac1b-c184-4799-8138-bcecb5bc3181	\N	\N	\N	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	110.00	0.00	\N	5.50	0.00	115.50	115.50	UPI	\N	4	\N	2026-11-30 10:10:43.915167	2026-11-30 10:14:43.449436
20c2bd77-325a-4e3b-879f-3d7152b840f7	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261127-0015	DINE_IN	COMPLETED	368efc3e-1535-45a8-858b-b49baef8a0b6	\N	Dine-in Guest	\N	\N	\N	780.00	0.00	\N	39.00	0.00	819.00	819.00	UPI	\N	6	\N	2026-11-27 16:36:41.555444	2026-11-27 16:37:14.293761
a12c1241-06c0-4a27-8e34-fbd76766cec2	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261121-0003	TAKEAWAY	SERVED	\N	\N	\N	\N	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	280.00	0.00	\N	14.00	0.00	294.00	294.00	UPI	\N	6	\N	2026-11-21 16:01:10.246839	2026-11-21 16:02:01.751227
9ee122f7-4168-4b5b-96a1-d074bfcf8b63	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261121-0002	TAKEAWAY	SERVED	\N	\N	\N	\N	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	70.00	0.00	\N	3.50	0.00	73.50	73.50	UPI	\N	6	\N	2026-11-21 16:00:40.656728	2026-11-21 16:02:02.739472
6063d6d4-11ba-4fea-b0ad-682888dd5fac	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261127-0008	DINE_IN	CANCELLED	368efc3e-1535-45a8-858b-b49baef8a0b6	c1093e82-c024-4723-8c85-aded1b627979	Ram Das	6289171795	\N	\N	1445.00	0.00	\N	72.25	0.00	1517.25	1517.25	UPI	\N	15	\N	2026-11-27 13:08:22.471777	2026-11-27 13:36:40.379264
550d85f8-6c01-4318-a464-d9f536123748	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261127-0004	DINE_IN	CANCELLED	552fb9ae-a488-4e30-af1c-54f157323043	b1bd609a-612a-4d0b-a0c3-a731ab50d87d	Deb Das	9638527410	\N	\N	110.00	0.00	\N	5.50	0.00	115.50	115.50	UPI	\N	11	\N	2026-11-27 12:35:57.35346	2026-11-27 12:56:38.98545
3bfcd589-a138-4535-a47d-0e2ba4df7c08	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261121-0004	DINE_IN	CANCELLED	552fb9ae-a488-4e30-af1c-54f157323043	\N	\N	\N	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	110.00	0.00	\N	5.50	0.00	115.50	115.50	UPI	\N	10	\N	2026-11-21 16:03:09.008569	2026-11-21 16:04:11.21806
594e218d-a4d0-4eb6-9261-3454824a1cd8	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261127-0005	DINE_IN	CANCELLED	368efc3e-1535-45a8-858b-b49baef8a0b6	479e408b-19c6-42e3-a146-733c787fdbfc	Dine-in Guest	6289171798	\N	\N	2870.00	0.00	\N	143.50	0.00	3013.50	3013.50	UPI	\N	14	\N	2026-11-27 12:41:44.132991	2026-11-27 12:56:50.051936
351421c4-d391-47ea-bc56-46de73e14279	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261127-0009	DINE_IN	CANCELLED	7c2c487a-8d08-4cc3-b748-175614637cda	b1bd609a-612a-4d0b-a0c3-a731ab50d87d	Deb Das	9638527410	\N	\N	430.00	0.00	\N	21.50	0.00	451.50	451.50	UPI	\N	10	\N	2026-11-27 13:26:52.227049	2026-11-27 13:43:33.39337
0a560353-8042-4294-8019-cb64f9218ef6	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261127-0003	DINE_IN	CANCELLED	7c2c487a-8d08-4cc3-b748-175614637cda	\N	Dine-in Guest	963852741	\N	\N	1195.00	0.00	\N	59.75	0.00	1254.75	1254.75	UPI	\N	18	\N	2026-11-27 09:24:42.527684	2026-11-27 12:56:59.620482
48a9e262-2682-415c-97db-f474fd09c535	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261127-0016	DINE_IN	COMPLETED	368efc3e-1535-45a8-858b-b49baef8a0b6	\N	Dine-in Guest	\N	\N	\N	1040.00	0.00	\N	52.00	0.00	1092.00	1092.00	UPI	\N	6	\N	2026-11-27 16:38:51.346649	2026-11-27 16:39:58.261277
367e2ea5-100a-4008-ac90-09147a9f3b16	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261130-0003	TAKEAWAY	SERVED	\N	\N	\N	\N	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	200.00	0.00	\N	10.00	0.00	210.00	210.00	UPI	\N	3	\N	2026-11-30 10:17:27.869099	2026-11-30 12:08:22.912098
a0c4ee5c-a119-48f1-97d4-44fb4d9cd135	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261127-0016	DINE_IN	COMPLETED	7c2c487a-8d08-4cc3-b748-175614637cda	\N	Dine-in Guest	\N	\N	\N	965.00	0.00	\N	48.25	0.00	1013.25	1013.25	UPI	\N	6	\N	2026-11-27 16:38:51.237675	2026-11-27 16:40:41.013933
295040ce-240b-47d4-bca1-4927c3b23cb3	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261123-0001	TAKEAWAY	SERVED	\N	\N	\N	\N	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	410.00	0.00	\N	20.50	0.00	430.50	430.50	UPI	\N	6	\N	2026-11-23 16:21:14.79543	2026-11-23 16:21:53.01419
003d152e-95d8-4c26-be95-53253cf49db6	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261130-0004	TAKEAWAY	SERVED	\N	\N	\N	\N	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	70.00	0.00	\N	3.50	0.00	73.50	73.50	UPI	\N	3	\N	2026-11-30 10:17:38.244228	2026-11-30 12:08:24.167977
2bb2f513-8cc5-4b13-b6d7-9a58e5c3f629	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261127-0006	DINE_IN	CANCELLED	7c2c487a-8d08-4cc3-b748-175614637cda	caaa40c9-8368-4d88-a22d-628b7dfa1d92	Biswarop	6543217890	\N	\N	920.00	0.00	\N	46.00	0.00	966.00	966.00	UPI	\N	10	\N	2026-11-27 12:54:20.801812	2026-11-27 13:02:40.545384
8431ebde-25bd-44a5-b8dd-ed20623832b1	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261130-0005	DINE_IN	CANCELLED	7da3ac1b-c184-4799-8138-bcecb5bc3181	\N	\N	\N	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	100.00	0.00	\N	5.00	0.00	105.00	0.00	CASH	\N	3	\N	2026-11-30 13:45:59.550628	2026-11-30 13:46:40.076067
2610c5a1-db11-46f9-83ae-c733adb06a4f	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261127-0001	DINE_IN	CANCELLED	552fb9ae-a488-4e30-af1c-54f157323043	\N	Sayar Kumar	9638527410	\N	\N	1690.00	0.00	\N	84.50	0.00	1774.50	0.00	CASH	\N	6	\N	2026-11-27 08:51:33.394934	2026-11-27 09:08:14.255842
1553c52c-5d54-47f5-a57b-73e403ed102d	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261127-0010	DINE_IN	CANCELLED	368efc3e-1535-45a8-858b-b49baef8a0b6	595693ba-be6b-4b3b-a1e9-33b221ecbb4c	Debu Das	6289171755	\N	\N	760.00	0.00	\N	38.00	0.00	798.00	798.00	UPI	\N	10	\N	2026-11-27 13:35:26.812017	2026-11-27 13:43:40.705057
b6096d59-604f-43e5-96a5-3170cffe030e	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261130-0006	DINE_IN	CANCELLED	7da3ac1b-c184-4799-8138-bcecb5bc3181	\N	\N	\N	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	100.00	0.00	\N	5.00	0.00	105.00	0.00	CASH	\N	3	\N	2026-11-30 13:46:52.559141	2026-11-30 13:47:04.156994
af28548b-62a7-4425-baac-58900fb31e31	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261128-0001	DINE_IN	COMPLETED	5727b04b-85a0-4c48-b8a4-b3678161cb38	\N	Served by: Naiyo24: Baghajatin Waiter / Captain	\N	862bce4a-f055-4657-a1de-fbfc49f65da4	\N	740.00	0.00	\N	37.00	0.00	777.00	777.00	UPI	\N	6	\N	2026-11-28 16:06:10.414191	2026-11-28 16:09:50.029378
0321a4dc-df48-4d7f-a156-7815d987f87e	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261127-0007	DINE_IN	CANCELLED	88c4ae3d-4f88-46b9-9f06-48e325e1b76b	91e93d0f-416d-4787-8172-c39c1847aa7b	Debayan	9331694359	\N	\N	350.00	0.00	\N	17.50	0.00	367.50	367.50	UPI	\N	10	\N	2026-11-27 13:00:43.036027	2026-11-27 13:09:11.57738
7965d622-f6b1-4069-901f-1170e118f001	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261127-0012	DINE_IN	COMPLETED	88c4ae3d-4f88-46b9-9f06-48e325e1b76b	d46c184f-7dfd-483f-9814-692144b134c8	Mudassar Sayeed	6325419780	\N	\N	350.00	0.00	\N	17.50	0.00	367.50	367.50	UPI	\N	6	\N	2026-11-27 13:53:01.420333	2026-11-27 13:57:08.752348
9788c529-8648-4cbb-931e-5e63db0e58c6	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261130-0001	DINE_IN	CANCELLED	7da3ac1b-c184-4799-8138-bcecb5bc3181	\N	\N	\N	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	100.00	0.00	\N	5.00	0.00	105.00	105.00	UPI	\N	10	\N	2026-11-30 10:02:06.205222	2026-11-30 13:58:09.853924
63615701-9b21-4342-9e6b-88697e0c6f5d	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261128-0003	DINE_IN	COMPLETED	7c2c487a-8d08-4cc3-b748-175614637cda	\N	SHAMIM KHAN	\N	\N	\N	600.00	0.00	\N	30.00	0.00	630.00	630.00	UPI	extra spicy	5	\N	2026-11-28 16:06:31.000204	2026-11-28 16:10:17.589023
7168d1c3-f476-40c1-b9e1-0a26036b585e	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261128-0005	DINE_IN	COMPLETED	552fb9ae-a488-4e30-af1c-54f157323043	\N	Dine-in Guest	\N	\N	\N	340.00	0.00	\N	17.00	0.00	357.00	357.00	UPI	\N	4	\N	2026-11-28 16:07:27.320295	2026-11-28 16:10:38.416557
61ec0c79-a657-4279-a63a-bc7566b58a36	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261128-0004	DINE_IN	CANCELLED	552fb9ae-a488-4e30-af1c-54f157323043	\N	Dine-in Guest	\N	\N	\N	350.00	0.00	\N	17.50	0.00	367.50	0.00	CASH	\N	5	\N	2026-11-28 16:07:21.943651	2026-11-28 16:10:39.020671
826c27b5-279a-4f12-a0a0-b3b1b2a73171	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261128-0002	DINE_IN	CANCELLED	552fb9ae-a488-4e30-af1c-54f157323043	\N	Dine-in Guest	\N	\N	\N	540.00	0.00	\N	27.00	0.00	567.00	0.00	CASH	\N	5	\N	2026-11-28 16:06:17.05253	2026-11-28 16:10:39.020686
f9738202-6ca8-4b10-8980-4be5a497d8b7	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261128-0006	DINE_IN	COMPLETED	7c2c487a-8d08-4cc3-b748-175614637cda	\N	Debasish	\N	\N	\N	690.00	0.00	\N	34.50	0.00	724.50	724.50	UPI	\N	5	\N	2026-11-28 17:12:44.798625	2026-11-28 17:14:12.903548
23c95f57-bd1e-4fd1-b002-e5a15a8c2998	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261128-0007	DINE_IN	CANCELLED	7c2c487a-8d08-4cc3-b748-175614637cda	\N	Dine-in Guest	\N	\N	\N	350.00	0.00	\N	17.50	0.00	367.50	0.00	CASH	\N	6	\N	2026-11-28 17:13:35.976148	2026-11-28 17:14:13.696385
b064153c-d8f5-495f-9857-4c9d1f0e6912	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261128-0008	DINE_IN	COMPLETED	7c2c487a-8d08-4cc3-b748-175614637cda	\N	Dine-in Guest	\N	\N	\N	340.00	0.00	\N	17.00	0.00	357.00	357.00	UPI	\N	6	\N	2026-11-28 17:15:01.170456	2026-11-28 17:15:24.298695
a80b4719-f369-402a-934b-23cc29955399	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261130-0009	DINE_IN	COMPLETED	7da3ac1b-c184-4799-8138-bcecb5bc3181	\N	\N	\N	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	690.00	0.00	\N	34.50	0.00	724.50	724.50	UPI	\N	6	\N	2026-11-30 14:55:25.922023	2026-11-30 15:22:44.086111
db369ff8-161f-4226-839d-c67635bfe602	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261130-0010	DINE_IN	CANCELLED	552fb9ae-a488-4e30-af1c-54f157323043	\N	Dine-in Guest	\N	\N	\N	360.00	0.00	\N	18.00	0.00	378.00	0.00	CASH	[REJECTED: Item out of stock or table unavailable]	1	\N	2026-11-30 16:25:35.523141	2026-11-30 16:25:47.305601
cc9623d8-033b-4cd1-bc92-641144fb4710	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261202-0003	TAKEAWAY	SERVED	\N	\N	\N	\N	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	1460.00	0.00	\N	73.00	0.00	1533.00	1533.00	UPI	\N	6	\N	2026-12-02 12:38:34.478308	2026-12-03 09:08:06.774554
bd4d1c37-be41-4498-849d-3ba5893c6d81	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261201-0003	TAKEAWAY	SERVED	\N	\N	\N	\N	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	500.00	0.00	\N	25.00	0.00	525.00	525.00	UPI	\N	4	\N	2026-12-01 16:05:12.69086	2026-12-01 18:15:27.654903
bb06300b-4028-4d5c-9b7b-a780045eeb69	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261130-0007	TAKEAWAY	SERVED	\N	\N	\N	\N	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	100.00	0.00	\N	5.00	0.00	105.00	0.00	CASH	\N	5	\N	2026-11-30 13:56:19.895969	2026-11-30 13:57:52.259095
8b9ac5d1-e6d4-4ae6-a8d9-342c16157a67	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261130-0011	DINE_IN	CANCELLED	7da3ac1b-c184-4799-8138-bcecb5bc3181	\N	\N	\N	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	280.00	0.00	\N	14.00	0.00	294.00	0.00	CASH	\N	3	\N	2026-11-30 17:45:17.416168	2026-11-30 17:46:11.80317
92297b2e-d413-4bdb-8ea9-c965e61e228f	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261130-0013	DINE_IN	COMPLETED	552fb9ae-a488-4e30-af1c-54f157323043	\N	Dine-in Guest	\N	\N	\N	710.00	0.00	\N	35.50	0.00	745.50	745.50	UPI	\N	7	\N	2026-11-30 18:48:34.492383	2026-11-30 18:50:14.630664
b81cc4ef-5fc8-4eb4-af1a-1c59408dbd54	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261130-0012	DINE_IN	CANCELLED	552fb9ae-a488-4e30-af1c-54f157323043	\N	Dine-in Guest	\N	\N	\N	470.00	0.00	\N	23.50	0.00	493.50	493.50	UPI	\N	8	\N	2026-11-30 18:45:37.307947	2026-11-30 18:50:15.417344
8b52a374-fa73-4833-953e-a927f5e7a59e	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261130-0008	TAKEAWAY	SERVED	\N	\N	\N	\N	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	100.00	0.00	\N	5.00	0.00	105.00	0.00	CASH	\N	5	\N	2026-11-30 14:46:25.696456	2026-11-30 14:56:46.831343
2b63c741-325d-4bc4-ab59-21e3d281a122	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261202-0002	TAKEAWAY	COMPLETED	\N	\N	\N	\N	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	540.00	0.00	\N	27.00	0.00	567.00	567.00	CASH	\N	3	\N	2026-12-02 08:42:30.593528	2026-12-02 08:42:31.636055
3fc6fce7-7eb0-45a5-b4e8-176c4f82d02b	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261201-0001	TAKEAWAY	SERVED	\N	\N	\N	\N	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	500.00	0.00	\N	25.00	0.00	525.00	0.00	CASH	\N	4	\N	2026-12-01 16:04:42.971573	2026-12-01 16:07:02.636646
26e12701-0103-4d46-bd94-7678a0424ed7	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261201-0002	TAKEAWAY	SERVED	\N	\N	\N	\N	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	500.00	0.00	\N	25.00	0.00	525.00	0.00	CASH	\N	4	\N	2026-12-01 16:04:58.499798	2026-12-01 16:07:02.985281
b2469b4e-cca6-435f-a3ce-19b899ab0d15	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	ORD-20261202-0001	TAKEAWAY	SERVED	\N	\N	\N	\N	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	540.00	0.00	\N	27.00	0.00	567.00	0.00	CASH	\N	5	\N	2026-12-02 08:41:31.540336	2026-12-02 12:39:30.518999
\.


--
-- Data for Name: restaurant_outlets; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.restaurant_outlets (id, tenant_id, shop_id, name, code, timezone, currency, service_settings, allow_negative_stock, is_active, address, city, state, pin_code, country, phone, email, outlet_type, gstin, fssai, invoice_prefix, tax_rate, opening_time, closing_time, weekly_closing, description, logo_url, upi_id, bank_name, bank_account_no, bank_ifsc, bank_branch, bank_account_name, created_at, updated_at) FROM stdin;
03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	\N	Naiyo24: Baghajatin	OUT001	Asia/Kolkata (IST +5:30)	INR (₹)	{"phone": "+91 6289171798", "address": "1/30 Chittaranjan Colony, West Bengal, PIN: 700032", "city": "Kolkata", "state": "West Bengal", "pin_code": "700032", "country": "India", "email": "naiyo24@gmail.com", "outlet_type": "Dine-in, Takeaway & Delivery", "gstin": "29AAAAA0000A1Z5", "fssai": "12826001000123", "invoice_prefix": "SB", "tax_rate": 5, "opening_time": "09:00 AM", "closing_time": "11:00 PM", "weekly_closing": "None (Open 7 Days)", "description": "Main Branch", "logo_url": "/uploads/shop/logo_naiyo_black_nobg.png", "upi_id": "debubaidya100-8@okaxis", "bank_name": "Kotak Mahindra Bank", "bank_account_no": null, "bank_ifsc": "KKBK0014", "bank_branch": "Park Street", "bank_account_name": "Naiyo24 Pvt. Ltd.", "account_holder_name": "Naiyo24 Pvt. Ltd.", "is_primary": true, "extra_data": {"outlet_type": "Dine-in, Takeaway & Delivery", "description": "Main Branch", "address_line1": "1/30 Chittaranjan Colony", "address_line2": "", "state": "West Bengal", "pin_code": "700032", "country": "India", "email": "naiyo24@gmail.com", "lat_lng": "", "time_zone": "Asia/Kolkata (IST +5:30)", "currency": "INR (\\u20b9)", "opening_time": "09:00 AM", "closing_time": "11:00 PM", "weekly_closing": "None (Open 7 Days)", "enable_dine_in": true, "enable_takeaway": true, "enable_delivery": true, "gst_status": "Registered (Regular)", "gstin": "29AAAAA0000A1Z5", "invoice_prefix": "SB", "bill_number_format": "{PREFIX}-{YYYY}-{0001}", "tax_rate": 5, "rounding": "Round to Nearest Rupee", "receipt_footer": "Thank you for dining with us! Visit again.", "fssai": "12826001000123", "upi_id": "debubaidya100-8@okaxis", "bank_account_name": "Naiyo24 Pvt. Ltd.", "bank_name": "Kotak Mahindra Bank", "bank_account": "401310110007089", "bank_ifsc": "KKBK0014", "bank_branch": "Park Street", "manager_id": null, "assigned_staff": [], "allow_multi_outlet": true, "max_discount_limit": 20, "max_refund_limit": 2000, "logo_url": "/uploads/shop/logo_naiyo_black_nobg.png", "module_accounts": {"pos": {"name": "Naiyo24: Baghajatin POS Cashier", "username": "out001_pos", "password": "out001_pos@123", "role": "CASHIER"}, "kitchen": {"name": "Naiyo24: Baghajatin Kitchen Display", "username": "out001_kds", "password": "out001_kds@123", "role": "KITCHEN"}, "inventory": {"name": "Naiyo24: Baghajatin Inventory & Purchase", "username": "out001_inv", "password": "out001_inv@123", "role": "MANAGER"}, "crm": {"name": "Naiyo24: Baghajatin CRM & Reports", "username": "out001_crm", "password": "out001_crm@123", "role": "MANAGER"}, "waiter": {"name": "Naiyo24: Baghajatin Waiter / Captain", "username": "out001_waiter", "password": "out001_waiter@123", "role": "WAITER"}}}, "module_accounts": {"pos": {"name": "Naiyo24: Baghajatin POS Cashier", "username": "out001_pos", "password": "out001_pos@123", "role": "CASHIER"}, "kitchen": {"name": "Naiyo24: Baghajatin Kitchen Display", "username": "out001_kds", "password": "out001_kds@123", "role": "KITCHEN"}, "inventory": {"name": "Naiyo24: Baghajatin Inventory & Purchase", "username": "out001_inv", "password": "out001_inv@123", "role": "MANAGER"}, "crm": {"name": "Naiyo24: Baghajatin CRM & Reports", "username": "out001_crm", "password": "out001_crm@123", "role": "MANAGER"}, "waiter": {"name": "Naiyo24: Baghajatin Waiter / Captain", "username": "out001_waiter", "password": "out001_waiter@123", "role": "WAITER"}}, "dine_in_enabled": true, "takeaway_enabled": true, "delivery_enabled": true, "gst_number": "29AAAAA0000A1Z5"}	t	t	1/30 Chittaranjan Colony	Kolkata	West Bengal	700032	India	+91 6289171798	naiyo24@gmail.com	Dine-in, Takeaway & Delivery	29AAAAA0000A1Z5	12826001000123	SB	5.00	09:00 AM	11:00 PM	None (Open 7 Days)	Main Branch	/uploads/shop/logo_naiyo_black_nobg.png	debubaidya100-8@okaxis	Kotak Mahindra Bank	\N	KKBK0014	Park Street	Naiyo24 Pvt. Ltd.	2026-11-21 09:07:02.17887	2026-11-21 10:32:29.836356
4b4fb85d-6cf3-401c-aebd-8f3c28958dea	54399fb3-b5a3-4d10-a1e0-f914adad771d	\N	The Brothers Kitchen	TBK-01	Asia/Kolkata	INR	{"phone": "+91 6289511989", "address": "Kolkata, West Bengal", "city": "Kolkata", "dine_in_enabled": true, "takeaway_enabled": true, "delivery_enabled": true, "outlet_type": "Dine-in, Takeaway & Delivery"}	t	t	\N	\N	\N	\N	India	\N	\N	\N	\N	\N	\N	5.00	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	2026-11-24 08:47:56.450027	2026-11-24 08:47:56.450031
6c2f5c31-3bde-4940-961f-a3e1b788778d	e3ac9380-a2ed-4ab1-9652-bed3e0fc158d	\N	The Brothers Kitchen	TBK001	Asia/Kolkata (IST +5:30)	INR (₹)	{"phone": "+91 6289511989", "address": "1B, Mistry Para Ln, Sector 1, Entally., West Bengal, PIN: 700014", "city": "Kolkata", "state": "West Bengal", "pin_code": "700014", "country": "India", "email": "", "outlet_type": "Takeaway & Delivery Counter", "gstin": "22AAAAA0000A1Z5", "fssai": "22826038000031", "invoice_prefix": "SB", "tax_rate": 5.0, "opening_time": "4:00 PM", "closing_time": "11:30 PM", "weekly_closing": "None (Open 7 Days)", "description": "Sector 1, Entally", "logo_url": "/uploads/shop/logo_images.jpeg", "upi_id": "iamajaz812@oksbi", "bank_name": "", "bank_account_no": null, "bank_ifsc": "", "bank_branch": "", "bank_account_name": "", "account_holder_name": null, "is_primary": true, "extra_data": {"outlet_type": "Takeaway & Delivery Counter", "description": "Sector 1, Entally", "address_line1": "1B, Mistry Para Ln, Sector 1, Entally.", "address_line2": "", "state": "West Bengal", "pin_code": "700014", "country": "India", "email": "", "lat_lng": "", "time_zone": "Asia/Kolkata (IST +5:30)", "currency": "INR (\\u20b9)", "opening_time": "4:00 PM", "closing_time": "11:30 PM", "weekly_closing": "None (Open 7 Days)", "enable_dine_in": false, "enable_takeaway": true, "enable_delivery": true, "gst_status": "Registered (Regular)", "gstin": "22AAAAA0000A1Z5", "invoice_prefix": "SB", "bill_number_format": "{PREFIX}-{YYYY}-{0001}", "tax_rate": 5.0, "rounding": "Round to Nearest Rupee", "receipt_footer": "Thank you for dining with us! Visit again.", "fssai": "22826038000031", "upi_id": "iamajaz812@oksbi", "bank_account_name": "", "bank_name": "", "bank_account": "", "bank_ifsc": "", "bank_branch": "", "manager_id": "e3433a0a-9a71-4cf8-8678-f5e6cb026c95", "assigned_staff": [], "allow_multi_outlet": true, "max_discount_limit": 20.0, "max_refund_limit": 2000.0, "logo_url": "/uploads/shop/logo_images.jpeg", "module_accounts": {"pos": {"name": "The Brothers Kitchen POS Cashier", "username": "tbk001_pos", "password": "tbk001_pos@123", "role": "CASHIER"}, "kitchen": {"name": "The Brothers Kitchen Kitchen Display", "username": "tbk001_kds", "password": "tbk001_kds@123", "role": "KITCHEN"}, "inventory": {"name": "The Brothers Kitchen Inventory & Purchase", "username": "tbk001_inv", "password": "tbk001_inv@123", "role": "MANAGER"}, "crm": {"name": "The Brothers Kitchen CRM & Reports", "username": "tbk001_crm", "password": "tbk001_crm@123", "role": "MANAGER"}, "waiter": {"name": "The Brothers Kitchen Waiter / Captain", "username": "tbk001_waiter", "password": "tbk001_waiter@123", "role": "WAITER"}}}, "module_accounts": {"pos": {"name": "The Brothers Kitchen POS Cashier", "username": "tbk001_pos", "password": "tbk001_pos@123", "role": "CASHIER"}, "kitchen": {"name": "The Brothers Kitchen Kitchen Display", "username": "tbk001_kds", "password": "tbk001_kds@123", "role": "KITCHEN"}, "inventory": {"name": "The Brothers Kitchen Inventory & Purchase", "username": "tbk001_inv", "password": "tbk001_inv@123", "role": "MANAGER"}, "crm": {"name": "The Brothers Kitchen CRM & Reports", "username": "tbk001_crm", "password": "tbk001_crm@123", "role": "MANAGER"}, "waiter": {"name": "The Brothers Kitchen Waiter / Captain", "username": "tbk001_waiter", "password": "tbk001_waiter@123", "role": "WAITER"}}, "dine_in_enabled": false, "takeaway_enabled": true, "delivery_enabled": true, "gst_number": "22AAAAA0000A1Z5"}	t	t	1B, Mistry Para Ln, Sector 1, Entally.	Kolkata	West Bengal	700014	India	+91 6289511989		Takeaway & Delivery Counter	22AAAAA0000A1Z5	22826038000031	SB	5.00	4:00 PM	11:30 PM	None (Open 7 Days)	Sector 1, Entally	/uploads/shop/logo_images.jpeg	iamajaz812@oksbi		\N				2026-11-24 09:21:47.031579	2026-11-24 09:22:32.375732
ae8a5ced-298c-400a-b043-7a3996692073	b02720fd-fd99-4129-bc46-0351fea7200e	\N	The Brothers Kitchen	TBK002	Asia/Kolkata (IST +5:30)	INR (₹)	{"phone": "+91 6289511989", "address": "1B, Mistry Para Ln, Sector 1, Entally, Kolkata, West Bengal", "city": "Kolkata", "state": "West Bengal", "pin_code": "700014", "country": "India", "email": "", "outlet_type": "Dine-in, Takeaway & Delivery", "gstin": "22AAAAA0000A1Z5", "fssai": "22826038000031", "invoice_prefix": "SB", "tax_rate": 5.0, "opening_time": "09:00 AM", "closing_time": "11:00 PM", "weekly_closing": "None (Open 7 Days)", "description": "Entally", "logo_url": "/uploads/shop/logo_images.jpeg", "upi_id": "sayarpaul2004@oksbi", "bank_name": "", "bank_account_no": null, "bank_ifsc": null, "bank_branch": null, "bank_account_name": null, "account_holder_name": null, "is_primary": true, "extra_data": {"outlet_type": "Dine-in, Takeaway & Delivery", "description": "Entally", "address_line1": "1B, Mistry Para Ln, Sector 1, Entally, Kolkata, West Bengal", "address_line2": "", "state": "West Bengal", "pin_code": "700014", "country": "India", "email": "", "lat_lng": "", "time_zone": "Asia/Kolkata (IST +5:30)", "currency": "INR (\\u20b9)", "opening_time": "09:00 AM", "closing_time": "11:00 PM", "weekly_closing": "None (Open 7 Days)", "enable_dine_in": true, "enable_takeaway": true, "enable_delivery": true, "gst_status": "Registered (Regular)", "gstin": "22AAAAA0000A1Z5", "invoice_prefix": "SB", "bill_number_format": "{PREFIX}-{YYYY}-{0001}", "tax_rate": 5.0, "rounding": "Round to Nearest Rupee", "receipt_footer": "Thank you for dining with us! Visit again.", "fssai": "22826038000031", "upi_id": "sayarpaul2004@oksbi", "bank_account_name": "", "bank_name": "", "bank_account": "", "bank_ifsc": "", "bank_branch": "", "manager_id": null, "assigned_staff": [], "allow_multi_outlet": true, "max_discount_limit": 20.0, "max_refund_limit": 2000.0, "logo_url": "/uploads/shop/logo_images.jpeg", "module_accounts": {"pos": {"name": "The Brothers Kitchen POS Cashier", "username": "tbk002_pos", "password": "tbk002_pos@123", "role": "CASHIER"}, "kitchen": {"name": "The Brothers Kitchen Kitchen Display", "username": "tbk002_kds", "password": "tbk002_kds@123", "role": "KITCHEN"}, "inventory": {"name": "The Brothers Kitchen Inventory & Purchase", "username": "tbk002_inv", "password": "tbk002_inv@123", "role": "MANAGER"}, "crm": {"name": "The Brothers Kitchen CRM & Reports", "username": "tbk002_crm", "password": "tbk002_crm@123", "role": "MANAGER"}, "waiter": {"name": "The Brothers Kitchen Waiter / Captain", "username": "tbk002_waiter", "password": "tbk002_waiter@123", "role": "WAITER"}}}, "module_accounts": {"pos": {"name": "The Brothers Kitchen POS Cashier", "username": "tbk002_pos", "password": "tbk002_pos@123", "role": "CASHIER"}, "kitchen": {"name": "The Brothers Kitchen Kitchen Display", "username": "tbk002_kds", "password": "tbk002_kds@123", "role": "KITCHEN"}, "inventory": {"name": "The Brothers Kitchen Inventory & Purchase", "username": "tbk002_inv", "password": "tbk002_inv@123", "role": "MANAGER"}, "crm": {"name": "The Brothers Kitchen CRM & Reports", "username": "tbk002_crm", "password": "tbk002_crm@123", "role": "MANAGER"}, "waiter": {"name": "The Brothers Kitchen Waiter / Captain", "username": "tbk002_waiter", "password": "tbk002_waiter@123", "role": "WAITER"}}, "dine_in_enabled": true, "takeaway_enabled": true, "delivery_enabled": true, "gst_number": "22AAAAA0000A1Z5"}	t	t	1B, Mistry Para Ln, Sector 1, Entally, Kolkata, West Bengal	Kolkata	West Bengal	700014	India	+91 6289511989		Dine-in, Takeaway & Delivery	22AAAAA0000A1Z5	22826038000031	SB	5.00	09:00 AM	11:00 PM	None (Open 7 Days)	Entally	/uploads/shop/logo_images.jpeg	sayarpaul2004@oksbi		\N	\N	\N	\N	2026-11-24 10:13:55.796324	2026-11-24 10:13:55.796328
745bc20b-7a2f-429a-9962-d9ce5828928d	687695e4-c0bb-4431-955f-521842e27d58	\N	The Brothers Kitchen	TBK001	Asia/Kolkata (IST +5:30)	INR (₹)	{"phone": "+91 6289511989", "address": "1B, Mistry Para Ln, Sector 1, Entally, Kolkata, West Bengal", "city": "Kolkata", "state": "West Bengal", "pin_code": "700014", "country": "India", "email": "", "outlet_type": "Dine-in, Takeaway & Delivery", "gstin": "22AAAAA0000A1Z5", "fssai": "22826038000031", "invoice_prefix": "SB", "tax_rate": 5.0, "opening_time": "04:00 PM", "closing_time": "11:30 PM", "weekly_closing": "None (Open 7 Days)", "description": "Entally", "logo_url": "/uploads/shop/logo_images.jpeg", "upi_id": "imajazz812@oksbi", "bank_name": "", "bank_account_no": null, "bank_ifsc": null, "bank_branch": null, "bank_account_name": null, "account_holder_name": null, "is_primary": true, "extra_data": {"outlet_type": "Dine-in, Takeaway & Delivery", "description": "Entally", "address_line1": "1B, Mistry Para Ln, Sector 1, Entally, Kolkata, West Bengal", "address_line2": "", "state": "West Bengal", "pin_code": "700014", "country": "India", "email": "", "lat_lng": "", "time_zone": "Asia/Kolkata (IST +5:30)", "currency": "INR (\\u20b9)", "opening_time": "04:00 PM", "closing_time": "11:30 PM", "weekly_closing": "None (Open 7 Days)", "enable_dine_in": true, "enable_takeaway": true, "enable_delivery": true, "gst_status": "Registered (Regular)", "gstin": "22AAAAA0000A1Z5", "invoice_prefix": "SB", "bill_number_format": "{PREFIX}-{YYYY}-{0001}", "tax_rate": 5.0, "rounding": "Round to Nearest Rupee", "receipt_footer": "Thank you for dining with us! Visit again.", "fssai": "22826038000031", "upi_id": "imajazz812@oksbi", "bank_account_name": "", "bank_name": "", "bank_account": "", "bank_ifsc": "", "bank_branch": "", "manager_id": null, "assigned_staff": [], "allow_multi_outlet": true, "max_discount_limit": 20.0, "max_refund_limit": 2000.0, "logo_url": "/uploads/shop/logo_images.jpeg", "module_accounts": {"pos": {"name": "The Brothers Kitchen POS Cashier", "username": "tbk001_pos", "password": "tbk001_pos@123", "role": "CASHIER"}, "kitchen": {"name": "The Brothers Kitchen Kitchen Display", "username": "tbk001_kds", "password": "tbk001_kds@123", "role": "KITCHEN"}, "inventory": {"name": "The Brothers Kitchen Inventory & Purchase", "username": "tbk001_inv", "password": "tbk001_inv@123", "role": "MANAGER"}, "crm": {"name": "The Brothers Kitchen CRM & Reports", "username": "tbk001_crm", "password": "tbk001_crm@123", "role": "MANAGER"}, "waiter": {"name": "The Brothers Kitchen Waiter / Captain", "username": "tbk001_waiter", "password": "tbk001_waiter@123", "role": "WAITER"}}}, "module_accounts": {"pos": {"name": "The Brothers Kitchen POS Cashier", "username": "tbk001_pos", "password": "tbk001_pos@123", "role": "CASHIER"}, "kitchen": {"name": "The Brothers Kitchen Kitchen Display", "username": "tbk001_kds", "password": "tbk001_kds@123", "role": "KITCHEN"}, "inventory": {"name": "The Brothers Kitchen Inventory & Purchase", "username": "tbk001_inv", "password": "tbk001_inv@123", "role": "MANAGER"}, "crm": {"name": "The Brothers Kitchen CRM & Reports", "username": "tbk001_crm", "password": "tbk001_crm@123", "role": "MANAGER"}, "waiter": {"name": "The Brothers Kitchen Waiter / Captain", "username": "tbk001_waiter", "password": "tbk001_waiter@123", "role": "WAITER"}}, "dine_in_enabled": true, "takeaway_enabled": true, "delivery_enabled": true, "gst_number": "22AAAAA0000A1Z5"}	t	t	1B, Mistry Para Ln, Sector 1, Entally, Kolkata, West Bengal	Kolkata	West Bengal	700014	India	+91 6289511989		Dine-in, Takeaway & Delivery	22AAAAA0000A1Z5	22826038000031	SB	5.00	04:00 PM	11:30 PM	None (Open 7 Days)	Entally	/uploads/shop/logo_images.jpeg	imajazz812@oksbi		\N	\N	\N	\N	2026-11-24 11:36:16.304048	2026-11-24 11:36:16.304055
\.


--
-- Data for Name: restaurant_purchase_order_items; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.restaurant_purchase_order_items (id, po_id, ingredient_id, quantity_ordered, quantity_received, unit, unit_price, tax_rate, tax_amount, total_price, notes) FROM stdin;
\.


--
-- Data for Name: restaurant_purchase_orders; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.restaurant_purchase_orders (id, outlet_id, tenant_id, supplier_id, po_number, status, order_date, expected_delivery_date, subtotal, tax_amount, total_amount, delivery_address, notes, created_by_id, approved_by_id, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: restaurant_recipes; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.restaurant_recipes (id, outlet_id, item_id, modifier_option_id, produced_ingredient_id, variant_name, yield_servings, instructions, items, created_at) FROM stdin;
\.


--
-- Data for Name: restaurant_refunds; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.restaurant_refunds (id, tender_id, order_id, amount, reason, authorized_by, created_at) FROM stdin;
\.


--
-- Data for Name: restaurant_shifts; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.restaurant_shifts (id, outlet_id, tenant_id, cashier_id, status, opened_at, closed_at, opening_cash, counted_cash, expected_cash, variance, notes) FROM stdin;
\.


--
-- Data for Name: restaurant_stock_audit_items; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.restaurant_stock_audit_items (id, audit_id, ingredient_id, ingredient_name, recipe_uom, purchase_uom, input_uom, previous_stock, expected_stock, physical_count, raw_input_count, variance, unit_cost_at_time, variance_rupees, status, notes, created_at) FROM stdin;
\.


--
-- Data for Name: restaurant_stock_audits; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.restaurant_stock_audits (id, batch_code, outlet_id, tenant_id, auditor_id, audit_date, audit_started_at, notes, total_items_audited, items_adjusted, total_surplus_rupees, total_deficit_rupees, net_variance_rupees, created_at) FROM stdin;
\.


--
-- Data for Name: restaurant_stock_ledger; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.restaurant_stock_ledger (id, ingredient_id, outlet_id, tenant_id, signed_quantity, unit_cost_at_time, total_cost, reason, source_type, source_id, actor_id, notes, created_at) FROM stdin;
\.


--
-- Data for Name: restaurant_stock_transfer_items; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.restaurant_stock_transfer_items (id, transfer_id, ingredient_id, destination_ingredient_id, ingredient_name, sku, unit, quantity_requested, quantity_dispatched, quantity_received, quantity_variance, unit_cost, total_cost, variance_reason, batch_number, expiry_date, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: restaurant_stock_transfers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.restaurant_stock_transfers (id, tenant_id, transfer_number, transfer_type, from_outlet_id, to_outlet_id, from_station, to_station, status, initiated_by_id, dispatched_by_id, received_by_id, dispatched_at, received_at, vehicle_number, driver_name, driver_phone, sender_signature, driver_signature, receiver_signature, total_items, total_valuation, notes, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: restaurant_suppliers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.restaurant_suppliers (id, outlet_id, tenant_id, name, code, contact_person, phone, email, address, gstin, fssai, payment_terms, bank_details, notes, is_active, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: restaurant_tables; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.restaurant_tables (id, outlet_id, tenant_id, table_code, section, capacity, status, is_active, created_at, updated_at) FROM stdin;
148a3513-545d-4e27-a139-fc29c2e5708d	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	T5	1st Floor	6	VACANT	t	2026-11-07 10:52:29.727544	2026-11-20 03:19:08.155578
88c4ae3d-4f88-46b9-9f06-48e325e1b76b	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	T4	1st Floor	2	VACANT	t	2026-11-05 04:41:33.972364	2026-11-27 08:27:08.728675
7da3ac1b-c184-4799-8138-bcecb5bc3181	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	1	3RD	10	VACANT	t	2026-11-28 09:29:10.189998	2026-11-30 12:16:11.393837
368efc3e-1535-45a8-858b-b49baef8a0b6	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	T3	1st Floor	6	VACANT	t	2026-10-29 07:09:48.7307	2026-11-27 11:09:58.252102
7c2c487a-8d08-4cc3-b748-175614637cda	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	T1	1st Floor	2	VACANT	t	2026-11-09 09:08:21.567962	2026-11-30 13:19:23.752219
552fb9ae-a488-4e30-af1c-54f157323043	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	T1	2nd Floor	2	VACANT	t	2026-11-13 08:30:43.983656	2026-11-30 13:20:14.621212
5727b04b-85a0-4c48-b8a4-b3678161cb38	03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	T2	1st Floor	4	VACANT	t	2026-10-27 04:42:57.904639	2026-11-28 10:39:50.002396
\.


--
-- Data for Name: restaurant_tenders; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.restaurant_tenders (id, order_id, tenant_id, method, amount, reference, status, cashier_id, idempotency_key, created_at) FROM stdin;
aa4d3b61-b111-42f5-b384-3ee770b94a2b	c7798e71-81d1-4c7f-8c57-b6d62ad98c9c	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	535.50	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-21 10:28:43.567905
cadccafb-c91b-4b7b-b4bb-1585ee777bda	9ee122f7-4168-4b5b-96a1-d074bfcf8b63	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	73.50	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-21 10:30:41.630465
63bf81c5-8d4b-42a1-a8cd-1abae23aebb6	a12c1241-06c0-4a27-8e34-fbd76766cec2	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	294.00	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-21 10:31:10.893562
fcdcdb99-8c3f-4e93-a84b-5400bc959354	3bfcd589-a138-4535-a47d-0e2ba4df7c08	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	115.50	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-21 10:33:09.71917
f59a94f6-b8f8-4776-b746-2dfd4d557707	3bfcd589-a138-4535-a47d-0e2ba4df7c08	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	115.50	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-21 10:33:44.504857
ea235ca4-76c1-499a-a55d-7ddb2b321032	295040ce-240b-47d4-bca1-4927c3b23cb3	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	430.50	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-23 10:51:15.919701
df96fd09-7260-4c53-805f-d494ae124d0f	57fb6df4-de6a-4cd1-bf02-1ba0d4a2cbe0	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	136.50	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-27 03:38:13.494864
d014d239-dedf-45e7-b539-dd032e12d476	57fb6df4-de6a-4cd1-bf02-1ba0d4a2cbe0	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	136.50	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-27 03:56:44.158532
c7adf53d-2cce-45f0-b4ec-f38ddecd96b3	0a560353-8042-4294-8019-cb64f9218ef6	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	1254.75	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-27 03:56:56.629275
440bf4ad-c607-49da-b35e-4e38c1f096c7	550d85f8-6c01-4318-a464-d9f536123748	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	115.50	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-27 07:08:09.334389
2bcf98bd-ac1f-42c9-8143-90cc83315129	594e218d-a4d0-4eb6-9261-3454824a1cd8	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	3013.50	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-27 07:14:02.799515
0f9fbbea-de26-480a-b628-65af1ec2841e	0a560353-8042-4294-8019-cb64f9218ef6	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	1254.75	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-27 07:14:25.040128
7b001656-a044-43d9-a09b-53cfc9785f4b	550d85f8-6c01-4318-a464-d9f536123748	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	115.50	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-27 07:14:44.186237
fbe2a301-ceef-4f19-a02e-8d6cfa85b2a7	2bb2f513-8cc5-4b13-b6d7-9a58e5c3f629	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	966.00	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-27 07:26:58.207497
b5ee6602-1078-4a1d-880c-448a6b4c0d6b	0321a4dc-df48-4d7f-a156-7815d987f87e	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	367.50	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-27 07:33:21.690833
702e5834-441f-41cf-87c9-cf79fc0f2f83	6063d6d4-11ba-4fea-b0ad-682888dd5fac	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	1517.25	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-27 07:40:02.79655
64eb21f0-07d7-4971-863b-afd2f3f147dd	351421c4-d391-47ea-bc56-46de73e14279	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	451.50	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-27 08:06:28.819645
83979aa4-cf00-4e0c-88e0-0118d9dc6103	1553c52c-5d54-47f5-a57b-73e403ed102d	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	798.00	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-27 08:06:39.889362
3d9b4931-0fe8-460d-9947-3cb104c64a5d	b61f6382-5790-40c8-93b0-1dfea7e70878	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	766.50	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-27 08:13:39.556189
8334c098-5bc5-4e19-8eff-a1426793e450	7965d622-f6b1-4069-901f-1170e118f001	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	367.50	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-27 08:27:08.765864
89e41ce7-8034-4956-8bf7-df4d4f452448	b61f6382-5790-40c8-93b0-1dfea7e70878	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	766.50	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-27 08:34:02.17813
88a8f79f-54b3-4ec1-882a-bf02e30c7ac4	b61f6382-5790-40c8-93b0-1dfea7e70878	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	766.50	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-27 08:36:33.097694
52eb1398-e574-4dff-8340-fa2f42386cc9	0003493f-b4dc-4608-b08f-bd12141d87c0	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	315.00	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-27 08:36:46.054918
0b91343e-32de-417c-9e44-03351377d5ca	fb39d9a2-4b31-47af-beef-21c6a51f4493	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	441.00	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-27 11:05:51.552137
aa02ce76-1c2b-40f0-956a-088a9371ef13	20c2bd77-325a-4e3b-879f-3d7152b840f7	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	819.00	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-27 11:07:14.318347
9a01b97e-0f76-48da-98cd-56393bd2f4a1	48a9e262-2682-415c-97db-f474fd09c535	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	1092.00	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-27 11:09:58.269334
b9254312-ad06-4873-a3d2-bb8d03043f7d	a0c4ee5c-a119-48f1-97d4-44fb4d9cd135	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	1013.25	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-27 11:10:41.021158
a80e812e-ac5f-4f1e-afec-0468982c7499	af28548b-62a7-4425-baac-58900fb31e31	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	777.00	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-28 10:39:50.038885
c292a104-125f-4bad-9d18-b5cb01744763	63615701-9b21-4342-9e6b-88697e0c6f5d	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	630.00	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-28 10:40:17.593162
4228e638-4cf0-4432-b8df-ed2a084bc65f	7168d1c3-f476-40c1-b9e1-0a26036b585e	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	357.00	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-28 10:40:38.419755
2b3014e3-aeb5-41bf-8d51-3ebef62b58bc	f9738202-6ca8-4b10-8980-4be5a497d8b7	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	724.50	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-28 11:44:12.910591
4b145bbe-4645-48ee-bb05-7e600cd34255	b064153c-d8f5-495f-9857-4c9d1f0e6912	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	357.00	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-28 11:45:24.303038
3b511739-bd29-4377-934a-3aa720323e11	9788c529-8648-4cbb-931e-5e63db0e58c6	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	105.00	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-30 04:32:30.68187
3d71d4d9-6b18-408f-8bc1-e3fbd56b0214	97f55c4f-074a-4804-8423-edb53b0ce5bf	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	115.50	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-30 04:40:53.90293
3ff627b8-48d6-4404-84e9-023bbd56e42a	97f55c4f-074a-4804-8423-edb53b0ce5bf	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	115.50	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-30 04:44:43.457785
6c6ee5a2-330b-4a3e-b1d0-1f1c97ff0f96	367e2ea5-100a-4008-ac90-09147a9f3b16	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	210.00	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-30 04:47:30.000455
97d98765-16f8-4282-a5e7-a9c1b1470dc2	003d152e-95d8-4c26-be95-53253cf49db6	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	73.50	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-30 04:47:39.840016
47916f18-bc60-4e2c-bdb3-612bd8dc2f0d	9788c529-8648-4cbb-931e-5e63db0e58c6	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	105.00	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-30 06:57:04.37993
ec730684-cf76-477d-bf7d-b97f3626e150	9788c529-8648-4cbb-931e-5e63db0e58c6	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	105.00	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-30 08:11:18.507483
9b239d28-ea0e-4f87-aeff-feb7a3059722	a80b4719-f369-402a-934b-23cc29955399	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	724.50	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-30 09:52:44.137828
7f5662ad-1c28-43ba-81a6-c367f051bb70	b81cc4ef-5fc8-4eb4-af1a-1c59408dbd54	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	493.50	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-30 13:17:49.094457
b06cda91-7db9-4804-926d-cecd4e5460dc	92297b2e-d413-4bdb-8ea9-c965e61e228f	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	745.50	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-11-30 13:20:14.639091
cb6f4d8b-b294-43a6-bbde-928d8ca69f64	bd4d1c37-be41-4498-849d-3ba5893c6d81	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	525.00	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-12-01 10:35:13.916832
d29dfba5-3ee6-4a22-89e0-fd491bf1f063	2b63c741-325d-4bc4-ab59-21e3d281a122	9f3670ca-438f-4251-984c-8fc230826a1b	CASH	567.00	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-12-02 03:12:31.649516
386fa1d7-ddcc-4375-9cdf-477665009fa9	cc9623d8-033b-4cd1-bc92-641144fb4710	9f3670ca-438f-4251-984c-8fc230826a1b	UPI	1533.00	\N	COMPLETED	0bfe058a-bc56-4fc5-b217-760ef8308187	\N	2026-12-02 07:08:35.511312
\.


--
-- Data for Name: service_plans; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.service_plans (id, category, plan_code, badge, name, description, price, gst_applicable, gst_rate, currency, features, sort_order, is_active, created_at, updated_at, offer_price) FROM stdin;
733d32df-5408-42fb-b1e8-fc9bce6306ba	RESTAURANT_WEBSITE	WEB_CUSTOMIZED	CUSTOM DESIGN	Customized	Launch your restaurant's own branded website & online menu	5999.00	t	18.00	INR	["Bespoke Restaurant Branding UI", "Photo Gallery & Table Booking", "WhatsApp & Social Integrations"]	3	t	2026-11-28 11:41:57.994633	2026-11-28 11:41:57.994634	\N
7c439023-0aa9-4292-97eb-21f992ff41a2	RESTAURANT_WEBSITE	WEB_BUSINESS	ENTERPRISE	Business Plan	Launch your restaurant's own branded website & online menu	12000.00	t	18.00	INR	["Multi-Branch Website Portal", "SEO Optimization + Speed CDN", "Priority Support & Updates"]	4	t	2026-11-28 11:41:57.994637	2026-11-28 11:41:57.994637	\N
fffd67f4-19e3-4911-94aa-0c17ff033bed	RESTAURANT_WEBSITE	WEB_STANDARD	BEST VALUE	Standard	Launch your restaurant's own branded website & online menu	1499.00	t	18.00	INR	["Custom Domain Connection", "Online Menu + Direct Ordering", "Google Maps & Contact Integration"]	2	t	2026-11-28 11:41:57.99463	2026-11-28 11:41:57.99463	499.00
a731881d-ef6b-4c3f-a765-2a07910e0877	RESTAURANT_WEBSITE	WEB_BASIC	ESSENTIAL	Basic	Launch your restaurant's own branded website & online menu	999.00	t	18.00	INR	["Restaurant Profile Page", "Digital Menu & Table QR Link", "Mobile-Friendly Responsive UI"]	1	t	2026-11-28 11:41:57.994626	2026-11-28 11:41:57.994626	0.00
437291fe-17bd-49a5-874e-1b7e4c24f240	INFLUENCER_MARKETING	INF_POPULAR_2	POPULAR	2 Influencers	Drive local food lovers & viral reels straight to your tables	8000.00	t	18.00	INR	["2 Verified Food Creators", "2 Reels + 4 Stories Coverage", "Save ₹2,000 on Bundle"]	2	t	2026-11-28 11:41:57.994614	2026-11-28 11:41:57.994614	7200.00
67489b4e-7110-4b6c-8d15-365958390ac2	INFLUENCER_MARKETING	INF_CITY_5	CITY REACH	5 Influencers	Drive local food lovers & viral reels straight to your tables	22000.00	t	18.00	INR	["5 Local & Micro-Influencers", "5 Reels + Multi-Day Buzz", "Dedicated Campaign Manager"]	3	t	2026-11-28 11:41:57.994618	2026-11-28 11:41:57.994619	18700.00
988f5f10-d47d-42c4-a525-b557ca90505d	INFLUENCER_MARKETING	INF_STARTER_1	STARTER	1 Influencer	Drive local food lovers & viral reels straight to your tables	5000.00	t	18.00	INR	["1 Verified Food Creator Visit", "1 Instagram Reel + 2 Stories", "Table QR & Location Tagging"]	1	t	2026-11-28 11:41:57.994595	2026-11-28 11:41:57.994608	4750.00
fe352c79-1f91-4bbb-acc1-9cb2dd6bff18	INFLUENCER_MARKETING	INF_MEGA_11	MEGA VIRAL	11 Influencers	Drive local food lovers & viral reels straight to your tables	50000.00	t	18.00	INR	["11 Top City Food Creators", "11 Reels + Viral Weekend Push", "Full Analytics & Footfall Boost"]	4	t	2026-11-28 11:41:57.994622	2026-11-28 11:41:57.994623	40000.00
\.


--
-- Data for Name: shop_settings; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.shop_settings (id, shop_id, shop_name, tagline, address, phone, landline, email, gst_number, drug_licence, cin_number, bank_name, branch_name, ac_holder_name, ac_number, ifsc_code, upi_id, terms_1, terms_2, terms_3, logo_url, qr_url) FROM stdin;
26908037-126b-4d0a-92fc-a28cc1ea57a9	03ed5320-1245-4830-bfb8-686d44d399b0	Naiyo24: Baghajatin		1/30 Chittaranjan Colony	6289171798			29AAAAA0000A1Z5	12826001000123	12826001000123	Kotak Mahindra Bank	Park Street	Naiyo24 Pvt. Ltd.	401310110007089	KKBK0014	debubaidya100-8@okaxis				/uploads/shop/logo_images.jpeg	\N
cde3a1f9-6217-4688-8902-4af4eaa6af87	745bc20b-7a2f-429a-9962-d9ce5828928d	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
\.


--
-- Data for Name: shops; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.shops (id, tenant_id, name, code, address, city, contact_number, status, is_primary, account_holder_name, created_at) FROM stdin;
03ed5320-1245-4830-bfb8-686d44d399b0	9f3670ca-438f-4251-984c-8fc230826a1b	Naiyo24: Baghajatin	OUT001	1/30 Chittaranjan Colony, West Bengal, PIN: 700032	Kolkata	+91 6289171798	Active	t	Naiyo24 Pvt. Ltd.	2026-11-21 09:07:02.384136
745bc20b-7a2f-429a-9962-d9ce5828928d	687695e4-c0bb-4431-955f-521842e27d58	The Brothers Kitchen	TBK001	1B, Mistry Para Ln, Sector 1, Entally, Kolkata, West Bengal	Kolkata	+91 6289511989	Active	t	\N	2026-11-24 11:36:16.539247
\.


--
-- Data for Name: subscription_payments; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.subscription_payments (id, subscription_id, tenant_id, amount, currency, payment_gateway, gateway_order_id, gateway_payment_id, status, payment_date, notes) FROM stdin;
ff6dd88d-990f-422d-bb41-696c3afa912d	d20a7428-894c-4314-a648-61cf5110fac5	9f3670ca-438f-4251-984c-8fc230826a1b	1.00	INR	RAZORPAY	INV-SUB-20261121-8FBD51	pay_U2mGzqfyFH4b19	SUCCESS	2026-11-21 15:10:45.270495	Payment for SirfBill Restaurant Pro by Super Admin
\.


--
-- Data for Name: subscription_plans; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.subscription_plans (id, plan_code, name, description, price, currency, billing_cycle, duration_days, features, is_active, is_popular, created_at, updated_at, gst_applicable, discount_pct) FROM stdin;
900de146-afad-4fb0-ad77-2e7481fd3b9b	RESTAURANT_PRO_299	SirfBill Restaurant Pro (1 Month)	1 Month plan: ₹299 base + 18% GST = ₹353.	299.00	INR	1 Month	30	["Fast Touch POS Billing & Multi-Station KOT Printing", "Complete Recipe Management & Automatic BOM Inventory Deductions", "Multi-Branch Real-Time Inventory & Stock Transfers", "Physical Stock Audit & Variance Reconciliation", "Wastage & Spoilage Loss Tracking with Rupee Costing", "Interactive Table Layout & Live Kitchen Display (KDS)", "Automated Purchase Orders & Vendor GRN Inwarding", "Role-Based Multi-Staff Logins & Daily Shift Closure Reports"]	t	f	2026-11-18 09:55:17.001643	2026-12-01 12:55:25.409335	t	0.00
bad067d5-bfa9-4e25-89f1-a0b34ec2bc85	RESTAURANT_PRO_3M	SirfBill Restaurant Pro (3 Months)	3 Months plan: ₹299 x 3 = ₹897 + 18% GST = ₹1,058.	897.00	INR	3 Months	90	["Fast Touch POS Billing & Multi-Station KOT Printing", "Complete Recipe Management & Automatic BOM Inventory Deductions", "Multi-Branch Real-Time Inventory & Stock Transfers", "Physical Stock Audit & Variance Reconciliation", "Wastage & Spoilage Loss Tracking with Rupee Costing", "Interactive Table Layout & Live Kitchen Display (KDS)", "Automated Purchase Orders & Vendor GRN Inwarding", "Role-Based Multi-Staff Logins & Daily Shift Closure Reports"]	t	t	2026-11-18 15:29:31.615872	2026-12-01 12:55:25.425602	t	0.00
60a28d3d-378e-4a79-a7d3-e7dcaa9f0c41	RESTAURANT_PRO_6M	SirfBill Restaurant Pro (6 Months - 5% OFF)	6 Months plan: ₹299 x 6 = ₹1,794 - 5% discount = ₹1,704 + 18% GST = ₹2,011.	1704.00	INR	6 Months	180	["Fast Touch POS Billing & Multi-Station KOT Printing", "Complete Recipe Management & Automatic BOM Inventory Deductions", "Multi-Branch Real-Time Inventory & Stock Transfers", "Physical Stock Audit & Variance Reconciliation", "Wastage & Spoilage Loss Tracking with Rupee Costing", "Interactive Table Layout & Live Kitchen Display (KDS)", "Automated Purchase Orders & Vendor GRN Inwarding", "Role-Based Multi-Staff Logins & Daily Shift Closure Reports"]	t	f	2026-11-18 15:29:31.618556	2026-12-01 12:55:25.321031	t	5.00
86f0cc0c-f018-40e5-88d9-80edaf98733b	RESTAURANT_PRO_12M	SirfBill Restaurant Pro (12 Months - 10% OFF)	12 Months plan: ₹299 x 12 = ₹3,588 - 10% discount = ₹3,229 + 18% GST = ₹3,810.	3229.00	INR	12 Months (1 Year)	365	["Fast Touch POS Billing & Multi-Station KOT Printing", "Complete Recipe Management & Automatic BOM Inventory Deductions", "Multi-Branch Real-Time Inventory & Stock Transfers", "Physical Stock Audit & Variance Reconciliation", "Wastage & Spoilage Loss Tracking with Rupee Costing", "Interactive Table Layout & Live Kitchen Display (KDS)", "Automated Purchase Orders & Vendor GRN Inwarding", "Role-Based Multi-Staff Logins & Daily Shift Closure Reports"]	t	f	2026-11-18 15:29:31.62013	2026-12-01 12:55:25.321051	t	10.00
\.


--
-- Data for Name: tenant_subscriptions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.tenant_subscriptions (id, tenant_id, outlet_id, plan_id, status, price_paid, currency, started_at, expires_at, payment_method, payment_reference, invoice_number, notes, auto_renew, purchased_by_id, created_at, updated_at) FROM stdin;
d20a7428-894c-4314-a648-61cf5110fac5	9f3670ca-438f-4251-984c-8fc230826a1b	03ed5320-1245-4830-bfb8-686d44d399b0	900de146-afad-4fb0-ad77-2e7481fd3b9b	ACTIVE	1.00	INR	2026-11-21 15:10:45.270495	2026-12-21 15:10:45.270495	RAZORPAY	pay_U2mGzqfyFH4b19	INV-SUB-20261121-8FBD51	Paid via Official Razorpay Payment Gateway	t	b6afb0b8-7814-405d-be8d-2c523bce6540	2026-11-21 15:10:45.293158	2026-11-21 15:10:45.293172
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users (id, tenant_id, outlet_id, role, phone, name, email, password, avatar_url, saved_addresses, is_active, location, created_at) FROM stdin;
0bfe058a-bc56-4fc5-b217-760ef8308187	9f3670ca-438f-4251-984c-8fc230826a1b	03ed5320-1245-4830-bfb8-686d44d399b0	CASHIER	+91 6289171798	Naiyo24: Baghajatin POS Cashier	out001_pos	out001_pos@123	\N	\N	t	\N	2026-11-21 09:07:02.423597
6e80259c-5ca1-49e6-bfcc-88040d7991e4	9f3670ca-438f-4251-984c-8fc230826a1b	03ed5320-1245-4830-bfb8-686d44d399b0	KITCHEN	+91 6289171798	Naiyo24: Baghajatin Kitchen Display	out001_kds	out001_kds@123	\N	\N	t	\N	2026-11-21 09:07:02.423611
217bf1e8-bbdd-41fc-b074-0e3670ad6537	9f3670ca-438f-4251-984c-8fc230826a1b	03ed5320-1245-4830-bfb8-686d44d399b0	MANAGER	+91 6289171798	Naiyo24: Baghajatin Inventory & Purchase	out001_inv	out001_inv@123	\N	\N	t	\N	2026-11-21 09:07:02.423617
bfe532d2-64ca-4100-a88b-015b671cfda7	9f3670ca-438f-4251-984c-8fc230826a1b	03ed5320-1245-4830-bfb8-686d44d399b0	MANAGER	+91 6289171798	Naiyo24: Baghajatin CRM & Reports	out001_crm	out001_crm@123	\N	\N	t	\N	2026-11-21 09:07:02.423624
862bce4a-f055-4657-a1de-fbfc49f65da4	9f3670ca-438f-4251-984c-8fc230826a1b	03ed5320-1245-4830-bfb8-686d44d399b0	WAITER	+91 6289171798	Naiyo24: Baghajatin Waiter / Captain	out001_waiter	out001_waiter@123	\N	\N	t	\N	2026-11-21 09:07:02.42363
b6afb0b8-7814-405d-be8d-2c523bce6540	9f3670ca-438f-4251-984c-8fc230826a1b	03ed5320-1245-4830-bfb8-686d44d399b0	ADMIN	+91 6289171798	Admin User	naiyo24@gmail.com	admin123	\N	\N	t	\N	2026-11-21 08:49:32.054924
45aaed29-3066-49ef-9286-e3820f79ebef	687695e4-c0bb-4431-955f-521842e27d58	745bc20b-7a2f-429a-9962-d9ce5828928d	CASHIER	+91 6289511989	The Brothers Kitchen POS Cashier	tbk001_pos	tbk001_pos@123	\N	\N	t	\N	2026-11-24 11:36:16.565775
975c7474-e77f-416d-bd6b-81c5db19ba93	687695e4-c0bb-4431-955f-521842e27d58	745bc20b-7a2f-429a-9962-d9ce5828928d	CHEF	+91 6289511989	The Brothers Kitchen Kitchen KDS	tbk001_kds	tbk001_kds@123	\N	\N	t	\N	2026-11-24 11:36:16.565787
04856ce8-80fc-4454-8367-1df9a2301b06	687695e4-c0bb-4431-955f-521842e27d58	745bc20b-7a2f-429a-9962-d9ce5828928d	INVENTORY	+91 6289511989	The Brothers Kitchen Inventory Manager	tbk001_inv	tbk001_inv@123	\N	\N	t	\N	2026-11-24 11:36:16.565794
ab293d8d-89b4-4075-8203-c2687b964695	687695e4-c0bb-4431-955f-521842e27d58	745bc20b-7a2f-429a-9962-d9ce5828928d	MANAGER	+91 6289511989	The Brothers Kitchen Store CRM & Reports	tbk001_crm	tbk001_crm@123	\N	\N	t	\N	2026-11-24 11:36:16.565802
fd390bf1-e465-4c0e-9771-b38d3996c0f3	687695e4-c0bb-4431-955f-521842e27d58	745bc20b-7a2f-429a-9962-d9ce5828928d	WAITER	+91 6289511989	The Brothers Kitchen Waiter Captain	tbk001_waiter	tbk001_waiter@123	\N	\N	t	\N	2026-11-24 11:36:16.565808
69ee6e2a-457e-4d92-9865-2ae34c41f4c7	687695e4-c0bb-4431-955f-521842e27d58	745bc20b-7a2f-429a-9962-d9ce5828928d	ADMIN	+916289511989	The Brothers Kitchen Admin	thebrotherskitchen@gmail.com	admin123	\N	\N	t	\N	2026-11-24 11:32:41.31396
388797b6-70a1-4fc9-91e5-61326070ad9a	03ed5320-1245-4830-bfb8-686d44d399b0	\N	USER	1234567890	sss	sbvidbi@gmail.com	\N	\N	null	t	\N	2026-12-14 09:38:21.366477
\.


--
-- Name: alembic_version alembic_version_pkc; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alembic_version
    ADD CONSTRAINT alembic_version_pkc PRIMARY KEY (version_num);


--
-- Name: distributors distributors_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.distributors
    ADD CONSTRAINT distributors_pkey PRIMARY KEY (id);


--
-- Name: hardware_orders hardware_orders_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hardware_orders
    ADD CONSTRAINT hardware_orders_pkey PRIMARY KEY (id);


--
-- Name: hardware_products hardware_products_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hardware_products
    ADD CONSTRAINT hardware_products_pkey PRIMARY KEY (id);


--
-- Name: restaurant_audit_events restaurant_audit_events_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_audit_events
    ADD CONSTRAINT restaurant_audit_events_pkey PRIMARY KEY (id);


--
-- Name: restaurant_crm_notifications restaurant_crm_notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_crm_notifications
    ADD CONSTRAINT restaurant_crm_notifications_pkey PRIMARY KEY (id);


--
-- Name: restaurant_customer_ledger restaurant_customer_ledger_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_customer_ledger
    ADD CONSTRAINT restaurant_customer_ledger_pkey PRIMARY KEY (id);


--
-- Name: restaurant_customers restaurant_customers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_customers
    ADD CONSTRAINT restaurant_customers_pkey PRIMARY KEY (id);


--
-- Name: restaurant_grn_items restaurant_grn_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_grn_items
    ADD CONSTRAINT restaurant_grn_items_pkey PRIMARY KEY (id);


--
-- Name: restaurant_grn restaurant_grn_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_grn
    ADD CONSTRAINT restaurant_grn_pkey PRIMARY KEY (id);


--
-- Name: restaurant_ingredient_categories restaurant_ingredient_categories_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_ingredient_categories
    ADD CONSTRAINT restaurant_ingredient_categories_pkey PRIMARY KEY (id);


--
-- Name: restaurant_ingredients restaurant_ingredients_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_ingredients
    ADD CONSTRAINT restaurant_ingredients_pkey PRIMARY KEY (id);


--
-- Name: restaurant_kitchen_events restaurant_kitchen_events_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_kitchen_events
    ADD CONSTRAINT restaurant_kitchen_events_pkey PRIMARY KEY (id);


--
-- Name: restaurant_kitchen_ticket_items restaurant_kitchen_ticket_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_kitchen_ticket_items
    ADD CONSTRAINT restaurant_kitchen_ticket_items_pkey PRIMARY KEY (id);


--
-- Name: restaurant_kitchen_tickets restaurant_kitchen_tickets_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_kitchen_tickets
    ADD CONSTRAINT restaurant_kitchen_tickets_pkey PRIMARY KEY (id);


--
-- Name: restaurant_loyalty_rules restaurant_loyalty_rules_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_loyalty_rules
    ADD CONSTRAINT restaurant_loyalty_rules_pkey PRIMARY KEY (id);


--
-- Name: restaurant_menu_categories restaurant_menu_categories_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_menu_categories
    ADD CONSTRAINT restaurant_menu_categories_pkey PRIMARY KEY (id);


--
-- Name: restaurant_menu_items restaurant_menu_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_menu_items
    ADD CONSTRAINT restaurant_menu_items_pkey PRIMARY KEY (id);


--
-- Name: restaurant_modifier_groups restaurant_modifier_groups_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_modifier_groups
    ADD CONSTRAINT restaurant_modifier_groups_pkey PRIMARY KEY (id);


--
-- Name: restaurant_order_lines restaurant_order_lines_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_order_lines
    ADD CONSTRAINT restaurant_order_lines_pkey PRIMARY KEY (id);


--
-- Name: restaurant_orders restaurant_orders_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_orders
    ADD CONSTRAINT restaurant_orders_pkey PRIMARY KEY (id);


--
-- Name: restaurant_outlets restaurant_outlets_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_outlets
    ADD CONSTRAINT restaurant_outlets_pkey PRIMARY KEY (id);


--
-- Name: restaurant_purchase_order_items restaurant_purchase_order_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_purchase_order_items
    ADD CONSTRAINT restaurant_purchase_order_items_pkey PRIMARY KEY (id);


--
-- Name: restaurant_purchase_orders restaurant_purchase_orders_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_purchase_orders
    ADD CONSTRAINT restaurant_purchase_orders_pkey PRIMARY KEY (id);


--
-- Name: restaurant_recipes restaurant_recipes_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_recipes
    ADD CONSTRAINT restaurant_recipes_pkey PRIMARY KEY (id);


--
-- Name: restaurant_refunds restaurant_refunds_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_refunds
    ADD CONSTRAINT restaurant_refunds_pkey PRIMARY KEY (id);


--
-- Name: restaurant_shifts restaurant_shifts_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_shifts
    ADD CONSTRAINT restaurant_shifts_pkey PRIMARY KEY (id);


--
-- Name: restaurant_stock_audit_items restaurant_stock_audit_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_stock_audit_items
    ADD CONSTRAINT restaurant_stock_audit_items_pkey PRIMARY KEY (id);


--
-- Name: restaurant_stock_audits restaurant_stock_audits_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_stock_audits
    ADD CONSTRAINT restaurant_stock_audits_pkey PRIMARY KEY (id);


--
-- Name: restaurant_stock_ledger restaurant_stock_ledger_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_stock_ledger
    ADD CONSTRAINT restaurant_stock_ledger_pkey PRIMARY KEY (id);


--
-- Name: restaurant_stock_transfer_items restaurant_stock_transfer_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_stock_transfer_items
    ADD CONSTRAINT restaurant_stock_transfer_items_pkey PRIMARY KEY (id);


--
-- Name: restaurant_stock_transfers restaurant_stock_transfers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_stock_transfers
    ADD CONSTRAINT restaurant_stock_transfers_pkey PRIMARY KEY (id);


--
-- Name: restaurant_suppliers restaurant_suppliers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_suppliers
    ADD CONSTRAINT restaurant_suppliers_pkey PRIMARY KEY (id);


--
-- Name: restaurant_tables restaurant_tables_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_tables
    ADD CONSTRAINT restaurant_tables_pkey PRIMARY KEY (id);


--
-- Name: restaurant_tenders restaurant_tenders_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_tenders
    ADD CONSTRAINT restaurant_tenders_pkey PRIMARY KEY (id);


--
-- Name: service_plans service_plans_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.service_plans
    ADD CONSTRAINT service_plans_pkey PRIMARY KEY (id);


--
-- Name: shop_settings shop_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.shop_settings
    ADD CONSTRAINT shop_settings_pkey PRIMARY KEY (id);


--
-- Name: shops shops_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.shops
    ADD CONSTRAINT shops_pkey PRIMARY KEY (id);


--
-- Name: subscription_payments subscription_payments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.subscription_payments
    ADD CONSTRAINT subscription_payments_pkey PRIMARY KEY (id);


--
-- Name: subscription_plans subscription_plans_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.subscription_plans
    ADD CONSTRAINT subscription_plans_pkey PRIMARY KEY (id);


--
-- Name: tenant_subscriptions tenant_subscriptions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tenant_subscriptions
    ADD CONSTRAINT tenant_subscriptions_pkey PRIMARY KEY (id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: idx_customers_name_trgm; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_customers_name_trgm ON public.restaurant_customers USING gin (name public.gin_trgm_ops);


--
-- Name: idx_customers_outlet_active; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_customers_outlet_active ON public.restaurant_customers USING btree (outlet_id, is_active);


--
-- Name: idx_customers_phone_trgm; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_customers_phone_trgm ON public.restaurant_customers USING gin (phone public.gin_trgm_ops);


--
-- Name: idx_grn_items_grn; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_grn_items_grn ON public.restaurant_grn_items USING btree (grn_id);


--
-- Name: idx_grn_items_ingredient; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_grn_items_ingredient ON public.restaurant_grn_items USING btree (ingredient_id);


--
-- Name: idx_grn_outlet; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_grn_outlet ON public.restaurant_grn USING btree (outlet_id);


--
-- Name: idx_grn_po; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_grn_po ON public.restaurant_grn USING btree (po_id);


--
-- Name: idx_grn_supplier; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_grn_supplier ON public.restaurant_grn USING btree (supplier_id);


--
-- Name: idx_ing_cat_outlet; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_ing_cat_outlet ON public.restaurant_ingredient_categories USING btree (outlet_id, is_active);


--
-- Name: idx_ing_cat_tenant; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_ing_cat_tenant ON public.restaurant_ingredient_categories USING btree (tenant_id);


--
-- Name: idx_ingredients_cat; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_ingredients_cat ON public.restaurant_ingredients USING btree (category_id);


--
-- Name: idx_ingredients_outlet_active; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_ingredients_outlet_active ON public.restaurant_ingredients USING btree (outlet_id, is_active);


--
-- Name: idx_ingredients_primary_supplier; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_ingredients_primary_supplier ON public.restaurant_ingredients USING btree (primary_supplier_id);


--
-- Name: idx_ingredients_tenant; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_ingredients_tenant ON public.restaurant_ingredients USING btree (tenant_id);


--
-- Name: idx_menu_items_name_trgm; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_menu_items_name_trgm ON public.restaurant_menu_items USING gin (name public.gin_trgm_ops);


--
-- Name: idx_menu_items_outlet_active; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_menu_items_outlet_active ON public.restaurant_menu_items USING btree (outlet_id, is_active);


--
-- Name: idx_menu_items_shortcode_trgm; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_menu_items_shortcode_trgm ON public.restaurant_menu_items USING gin (short_code public.gin_trgm_ops);


--
-- Name: idx_orders_customer_phone; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_orders_customer_phone ON public.restaurant_orders USING btree (customer_phone);


--
-- Name: idx_orders_outlet_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_orders_outlet_status ON public.restaurant_orders USING btree (outlet_id, status);


--
-- Name: idx_po_items_ingredient; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_po_items_ingredient ON public.restaurant_purchase_order_items USING btree (ingredient_id);


--
-- Name: idx_po_items_po; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_po_items_po ON public.restaurant_purchase_order_items USING btree (po_id);


--
-- Name: idx_po_outlet_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_po_outlet_status ON public.restaurant_purchase_orders USING btree (outlet_id, status);


--
-- Name: idx_po_supplier; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_po_supplier ON public.restaurant_purchase_orders USING btree (supplier_id);


--
-- Name: idx_po_tenant; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_po_tenant ON public.restaurant_purchase_orders USING btree (tenant_id);


--
-- Name: idx_recipes_modifier; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_recipes_modifier ON public.restaurant_recipes USING btree (modifier_option_id);


--
-- Name: idx_recipes_outlet; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_recipes_outlet ON public.restaurant_recipes USING btree (outlet_id);


--
-- Name: idx_recipes_produced_ing; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_recipes_produced_ing ON public.restaurant_recipes USING btree (produced_ingredient_id);


--
-- Name: idx_stock_audit_items_audit; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_stock_audit_items_audit ON public.restaurant_stock_audit_items USING btree (audit_id);


--
-- Name: idx_stock_audit_items_ing; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_stock_audit_items_ing ON public.restaurant_stock_audit_items USING btree (ingredient_id);


--
-- Name: idx_stock_audits_batch; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_stock_audits_batch ON public.restaurant_stock_audits USING btree (batch_code);


--
-- Name: idx_stock_audits_outlet; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_stock_audits_outlet ON public.restaurant_stock_audits USING btree (outlet_id);


--
-- Name: idx_stock_transfer_items_dest_ing; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_stock_transfer_items_dest_ing ON public.restaurant_stock_transfer_items USING btree (destination_ingredient_id);


--
-- Name: idx_stock_transfer_items_ing; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_stock_transfer_items_ing ON public.restaurant_stock_transfer_items USING btree (ingredient_id);


--
-- Name: idx_stock_transfer_items_transfer; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_stock_transfer_items_transfer ON public.restaurant_stock_transfer_items USING btree (transfer_id);


--
-- Name: idx_stock_transfers_dates; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_stock_transfers_dates ON public.restaurant_stock_transfers USING btree (created_at);


--
-- Name: idx_stock_transfers_from_outlet; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_stock_transfers_from_outlet ON public.restaurant_stock_transfers USING btree (from_outlet_id);


--
-- Name: idx_stock_transfers_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_stock_transfers_status ON public.restaurant_stock_transfers USING btree (tenant_id, status);


--
-- Name: idx_stock_transfers_tenant_number; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX idx_stock_transfers_tenant_number ON public.restaurant_stock_transfers USING btree (tenant_id, transfer_number);


--
-- Name: idx_stock_transfers_to_outlet; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_stock_transfers_to_outlet ON public.restaurant_stock_transfers USING btree (to_outlet_id);


--
-- Name: idx_sub_payments_sub; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_sub_payments_sub ON public.subscription_payments USING btree (subscription_id);


--
-- Name: idx_sub_payments_tenant; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_sub_payments_tenant ON public.subscription_payments USING btree (tenant_id);


--
-- Name: idx_sub_plans_code; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_sub_plans_code ON public.subscription_plans USING btree (plan_code);


--
-- Name: idx_suppliers_outlet; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_suppliers_outlet ON public.restaurant_suppliers USING btree (outlet_id, is_active);


--
-- Name: idx_suppliers_tenant; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_suppliers_tenant ON public.restaurant_suppliers USING btree (tenant_id);


--
-- Name: idx_tenant_sub_expires; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_tenant_sub_expires ON public.tenant_subscriptions USING btree (expires_at);


--
-- Name: idx_tenant_sub_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_tenant_sub_status ON public.tenant_subscriptions USING btree (status);


--
-- Name: idx_tenant_sub_tenant; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_tenant_sub_tenant ON public.tenant_subscriptions USING btree (tenant_id);


--
-- Name: idx_users_name_trgm; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_users_name_trgm ON public.users USING gin (name public.gin_trgm_ops);


--
-- Name: idx_users_phone_trgm; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_users_phone_trgm ON public.users USING gin (phone public.gin_trgm_ops);


--
-- Name: idx_users_tenant_role; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_users_tenant_role ON public.users USING btree (tenant_id, role);


--
-- Name: ix_distributors_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_distributors_name ON public.distributors USING btree (name);


--
-- Name: ix_distributors_tenant_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_distributors_tenant_id ON public.distributors USING btree (tenant_id);


--
-- Name: ix_hardware_orders_order_number; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX ix_hardware_orders_order_number ON public.hardware_orders USING btree (order_number);


--
-- Name: ix_hardware_orders_outlet_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_hardware_orders_outlet_id ON public.hardware_orders USING btree (outlet_id);


--
-- Name: ix_hardware_orders_product_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_hardware_orders_product_id ON public.hardware_orders USING btree (product_id);


--
-- Name: ix_hardware_orders_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_hardware_orders_status ON public.hardware_orders USING btree (status);


--
-- Name: ix_hardware_orders_tenant_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_hardware_orders_tenant_id ON public.hardware_orders USING btree (tenant_id);


--
-- Name: ix_hardware_products_category; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_hardware_products_category ON public.hardware_products USING btree (category);


--
-- Name: ix_hardware_products_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_hardware_products_name ON public.hardware_products USING btree (name);


--
-- Name: ix_hardware_products_sku; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX ix_hardware_products_sku ON public.hardware_products USING btree (sku);


--
-- Name: ix_restaurant_audit_events_outlet_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_audit_events_outlet_id ON public.restaurant_audit_events USING btree (outlet_id);


--
-- Name: ix_restaurant_audit_events_tenant_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_audit_events_tenant_id ON public.restaurant_audit_events USING btree (tenant_id);


--
-- Name: ix_restaurant_crm_notifications_customer_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_crm_notifications_customer_id ON public.restaurant_crm_notifications USING btree (customer_id);


--
-- Name: ix_restaurant_crm_notifications_outlet_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_crm_notifications_outlet_id ON public.restaurant_crm_notifications USING btree (outlet_id);


--
-- Name: ix_restaurant_crm_notifications_tenant_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_crm_notifications_tenant_id ON public.restaurant_crm_notifications USING btree (tenant_id);


--
-- Name: ix_restaurant_customer_ledger_customer_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_customer_ledger_customer_id ON public.restaurant_customer_ledger USING btree (customer_id);


--
-- Name: ix_restaurant_customer_ledger_idempotency_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX ix_restaurant_customer_ledger_idempotency_key ON public.restaurant_customer_ledger USING btree (idempotency_key);


--
-- Name: ix_restaurant_customer_ledger_order_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_customer_ledger_order_id ON public.restaurant_customer_ledger USING btree (order_id);


--
-- Name: ix_restaurant_customer_ledger_outlet_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_customer_ledger_outlet_id ON public.restaurant_customer_ledger USING btree (outlet_id);


--
-- Name: ix_restaurant_customer_ledger_tenant_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_customer_ledger_tenant_id ON public.restaurant_customer_ledger USING btree (tenant_id);


--
-- Name: ix_restaurant_customers_outlet_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_customers_outlet_id ON public.restaurant_customers USING btree (outlet_id);


--
-- Name: ix_restaurant_customers_phone; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_customers_phone ON public.restaurant_customers USING btree (phone);


--
-- Name: ix_restaurant_customers_tenant_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_customers_tenant_id ON public.restaurant_customers USING btree (tenant_id);


--
-- Name: ix_restaurant_grn_grn_number; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_grn_grn_number ON public.restaurant_grn USING btree (grn_number);


--
-- Name: ix_restaurant_grn_items_grn_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_grn_items_grn_id ON public.restaurant_grn_items USING btree (grn_id);


--
-- Name: ix_restaurant_grn_items_ingredient_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_grn_items_ingredient_id ON public.restaurant_grn_items USING btree (ingredient_id);


--
-- Name: ix_restaurant_grn_outlet_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_grn_outlet_id ON public.restaurant_grn USING btree (outlet_id);


--
-- Name: ix_restaurant_grn_po_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_grn_po_id ON public.restaurant_grn USING btree (po_id);


--
-- Name: ix_restaurant_grn_supplier_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_grn_supplier_id ON public.restaurant_grn USING btree (supplier_id);


--
-- Name: ix_restaurant_grn_tenant_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_grn_tenant_id ON public.restaurant_grn USING btree (tenant_id);


--
-- Name: ix_restaurant_ingredient_categories_code; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_ingredient_categories_code ON public.restaurant_ingredient_categories USING btree (code);


--
-- Name: ix_restaurant_ingredient_categories_outlet_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_ingredient_categories_outlet_id ON public.restaurant_ingredient_categories USING btree (outlet_id);


--
-- Name: ix_restaurant_ingredient_categories_tenant_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_ingredient_categories_tenant_id ON public.restaurant_ingredient_categories USING btree (tenant_id);


--
-- Name: ix_restaurant_ingredients_category_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_ingredients_category_id ON public.restaurant_ingredients USING btree (category_id);


--
-- Name: ix_restaurant_ingredients_outlet_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_ingredients_outlet_id ON public.restaurant_ingredients USING btree (outlet_id);


--
-- Name: ix_restaurant_ingredients_primary_supplier_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_ingredients_primary_supplier_id ON public.restaurant_ingredients USING btree (primary_supplier_id);


--
-- Name: ix_restaurant_ingredients_sku; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_ingredients_sku ON public.restaurant_ingredients USING btree (sku);


--
-- Name: ix_restaurant_ingredients_tenant_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_ingredients_tenant_id ON public.restaurant_ingredients USING btree (tenant_id);


--
-- Name: ix_restaurant_kitchen_events_ticket_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_kitchen_events_ticket_id ON public.restaurant_kitchen_events USING btree (ticket_id);


--
-- Name: ix_restaurant_kitchen_ticket_items_ticket_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_kitchen_ticket_items_ticket_id ON public.restaurant_kitchen_ticket_items USING btree (ticket_id);


--
-- Name: ix_restaurant_kitchen_tickets_order_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_kitchen_tickets_order_id ON public.restaurant_kitchen_tickets USING btree (order_id);


--
-- Name: ix_restaurant_loyalty_rules_tenant_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX ix_restaurant_loyalty_rules_tenant_id ON public.restaurant_loyalty_rules USING btree (tenant_id);


--
-- Name: ix_restaurant_menu_categories_outlet_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_menu_categories_outlet_id ON public.restaurant_menu_categories USING btree (outlet_id);


--
-- Name: ix_restaurant_menu_categories_tenant_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_menu_categories_tenant_id ON public.restaurant_menu_categories USING btree (tenant_id);


--
-- Name: ix_restaurant_menu_items_category_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_menu_items_category_id ON public.restaurant_menu_items USING btree (category_id);


--
-- Name: ix_restaurant_menu_items_outlet_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_menu_items_outlet_id ON public.restaurant_menu_items USING btree (outlet_id);


--
-- Name: ix_restaurant_menu_items_short_code; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_menu_items_short_code ON public.restaurant_menu_items USING btree (short_code);


--
-- Name: ix_restaurant_menu_items_tenant_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_menu_items_tenant_id ON public.restaurant_menu_items USING btree (tenant_id);


--
-- Name: ix_restaurant_modifier_groups_outlet_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_modifier_groups_outlet_id ON public.restaurant_modifier_groups USING btree (outlet_id);


--
-- Name: ix_restaurant_modifier_groups_tenant_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_modifier_groups_tenant_id ON public.restaurant_modifier_groups USING btree (tenant_id);


--
-- Name: ix_restaurant_order_lines_order_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_order_lines_order_id ON public.restaurant_order_lines USING btree (order_id);


--
-- Name: ix_restaurant_orders_idempotency_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX ix_restaurant_orders_idempotency_key ON public.restaurant_orders USING btree (idempotency_key);


--
-- Name: ix_restaurant_orders_order_number; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_orders_order_number ON public.restaurant_orders USING btree (order_number);


--
-- Name: ix_restaurant_orders_outlet_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_orders_outlet_id ON public.restaurant_orders USING btree (outlet_id);


--
-- Name: ix_restaurant_orders_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_orders_status ON public.restaurant_orders USING btree (status);


--
-- Name: ix_restaurant_orders_table_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_orders_table_id ON public.restaurant_orders USING btree (table_id);


--
-- Name: ix_restaurant_orders_tenant_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_orders_tenant_id ON public.restaurant_orders USING btree (tenant_id);


--
-- Name: ix_restaurant_outlets_code; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_outlets_code ON public.restaurant_outlets USING btree (code);


--
-- Name: ix_restaurant_outlets_shop_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_outlets_shop_id ON public.restaurant_outlets USING btree (shop_id);


--
-- Name: ix_restaurant_outlets_tenant_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_outlets_tenant_id ON public.restaurant_outlets USING btree (tenant_id);


--
-- Name: ix_restaurant_purchase_order_items_ingredient_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_purchase_order_items_ingredient_id ON public.restaurant_purchase_order_items USING btree (ingredient_id);


--
-- Name: ix_restaurant_purchase_order_items_po_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_purchase_order_items_po_id ON public.restaurant_purchase_order_items USING btree (po_id);


--
-- Name: ix_restaurant_purchase_orders_outlet_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_purchase_orders_outlet_id ON public.restaurant_purchase_orders USING btree (outlet_id);


--
-- Name: ix_restaurant_purchase_orders_po_number; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_purchase_orders_po_number ON public.restaurant_purchase_orders USING btree (po_number);


--
-- Name: ix_restaurant_purchase_orders_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_purchase_orders_status ON public.restaurant_purchase_orders USING btree (status);


--
-- Name: ix_restaurant_purchase_orders_supplier_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_purchase_orders_supplier_id ON public.restaurant_purchase_orders USING btree (supplier_id);


--
-- Name: ix_restaurant_purchase_orders_tenant_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_purchase_orders_tenant_id ON public.restaurant_purchase_orders USING btree (tenant_id);


--
-- Name: ix_restaurant_recipes_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_recipes_item_id ON public.restaurant_recipes USING btree (item_id);


--
-- Name: ix_restaurant_recipes_modifier_option_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_recipes_modifier_option_id ON public.restaurant_recipes USING btree (modifier_option_id);


--
-- Name: ix_restaurant_recipes_outlet_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_recipes_outlet_id ON public.restaurant_recipes USING btree (outlet_id);


--
-- Name: ix_restaurant_recipes_produced_ingredient_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_recipes_produced_ingredient_id ON public.restaurant_recipes USING btree (produced_ingredient_id);


--
-- Name: ix_restaurant_refunds_order_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_refunds_order_id ON public.restaurant_refunds USING btree (order_id);


--
-- Name: ix_restaurant_refunds_tender_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_refunds_tender_id ON public.restaurant_refunds USING btree (tender_id);


--
-- Name: ix_restaurant_shifts_outlet_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_shifts_outlet_id ON public.restaurant_shifts USING btree (outlet_id);


--
-- Name: ix_restaurant_shifts_tenant_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_shifts_tenant_id ON public.restaurant_shifts USING btree (tenant_id);


--
-- Name: ix_restaurant_stock_audit_items_audit_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_stock_audit_items_audit_id ON public.restaurant_stock_audit_items USING btree (audit_id);


--
-- Name: ix_restaurant_stock_audit_items_ingredient_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_stock_audit_items_ingredient_id ON public.restaurant_stock_audit_items USING btree (ingredient_id);


--
-- Name: ix_restaurant_stock_audits_auditor_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_stock_audits_auditor_id ON public.restaurant_stock_audits USING btree (auditor_id);


--
-- Name: ix_restaurant_stock_audits_batch_code; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX ix_restaurant_stock_audits_batch_code ON public.restaurant_stock_audits USING btree (batch_code);


--
-- Name: ix_restaurant_stock_audits_outlet_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_stock_audits_outlet_id ON public.restaurant_stock_audits USING btree (outlet_id);


--
-- Name: ix_restaurant_stock_audits_tenant_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_stock_audits_tenant_id ON public.restaurant_stock_audits USING btree (tenant_id);


--
-- Name: ix_restaurant_stock_ledger_ingredient_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_stock_ledger_ingredient_id ON public.restaurant_stock_ledger USING btree (ingredient_id);


--
-- Name: ix_restaurant_stock_ledger_outlet_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_stock_ledger_outlet_id ON public.restaurant_stock_ledger USING btree (outlet_id);


--
-- Name: ix_restaurant_stock_ledger_tenant_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_stock_ledger_tenant_id ON public.restaurant_stock_ledger USING btree (tenant_id);


--
-- Name: ix_restaurant_stock_transfer_items_destination_ingredient_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_stock_transfer_items_destination_ingredient_id ON public.restaurant_stock_transfer_items USING btree (destination_ingredient_id);


--
-- Name: ix_restaurant_stock_transfer_items_ingredient_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_stock_transfer_items_ingredient_id ON public.restaurant_stock_transfer_items USING btree (ingredient_id);


--
-- Name: ix_restaurant_stock_transfer_items_transfer_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_stock_transfer_items_transfer_id ON public.restaurant_stock_transfer_items USING btree (transfer_id);


--
-- Name: ix_restaurant_stock_transfers_from_outlet_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_stock_transfers_from_outlet_id ON public.restaurant_stock_transfers USING btree (from_outlet_id);


--
-- Name: ix_restaurant_stock_transfers_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_stock_transfers_status ON public.restaurant_stock_transfers USING btree (status);


--
-- Name: ix_restaurant_stock_transfers_tenant_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_stock_transfers_tenant_id ON public.restaurant_stock_transfers USING btree (tenant_id);


--
-- Name: ix_restaurant_stock_transfers_to_outlet_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_stock_transfers_to_outlet_id ON public.restaurant_stock_transfers USING btree (to_outlet_id);


--
-- Name: ix_restaurant_suppliers_code; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_suppliers_code ON public.restaurant_suppliers USING btree (code);


--
-- Name: ix_restaurant_suppliers_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_suppliers_name ON public.restaurant_suppliers USING btree (name);


--
-- Name: ix_restaurant_suppliers_outlet_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_suppliers_outlet_id ON public.restaurant_suppliers USING btree (outlet_id);


--
-- Name: ix_restaurant_suppliers_tenant_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_suppliers_tenant_id ON public.restaurant_suppliers USING btree (tenant_id);


--
-- Name: ix_restaurant_tables_outlet_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_tables_outlet_id ON public.restaurant_tables USING btree (outlet_id);


--
-- Name: ix_restaurant_tables_tenant_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_tables_tenant_id ON public.restaurant_tables USING btree (tenant_id);


--
-- Name: ix_restaurant_tenders_idempotency_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX ix_restaurant_tenders_idempotency_key ON public.restaurant_tenders USING btree (idempotency_key);


--
-- Name: ix_restaurant_tenders_order_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_tenders_order_id ON public.restaurant_tenders USING btree (order_id);


--
-- Name: ix_restaurant_tenders_tenant_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_restaurant_tenders_tenant_id ON public.restaurant_tenders USING btree (tenant_id);


--
-- Name: ix_service_plans_category; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_service_plans_category ON public.service_plans USING btree (category);


--
-- Name: ix_service_plans_plan_code; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX ix_service_plans_plan_code ON public.service_plans USING btree (plan_code);


--
-- Name: ix_shops_code; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_shops_code ON public.shops USING btree (code);


--
-- Name: ix_shops_tenant_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_shops_tenant_id ON public.shops USING btree (tenant_id);


--
-- Name: ix_subscription_payments_subscription_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_subscription_payments_subscription_id ON public.subscription_payments USING btree (subscription_id);


--
-- Name: ix_subscription_payments_tenant_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_subscription_payments_tenant_id ON public.subscription_payments USING btree (tenant_id);


--
-- Name: ix_subscription_plans_plan_code; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX ix_subscription_plans_plan_code ON public.subscription_plans USING btree (plan_code);


--
-- Name: ix_tenant_subscriptions_expires_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_tenant_subscriptions_expires_at ON public.tenant_subscriptions USING btree (expires_at);


--
-- Name: ix_tenant_subscriptions_outlet_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_tenant_subscriptions_outlet_id ON public.tenant_subscriptions USING btree (outlet_id);


--
-- Name: ix_tenant_subscriptions_plan_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_tenant_subscriptions_plan_id ON public.tenant_subscriptions USING btree (plan_id);


--
-- Name: ix_tenant_subscriptions_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_tenant_subscriptions_status ON public.tenant_subscriptions USING btree (status);


--
-- Name: ix_tenant_subscriptions_tenant_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_tenant_subscriptions_tenant_id ON public.tenant_subscriptions USING btree (tenant_id);


--
-- Name: ix_users_email; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_users_email ON public.users USING btree (email);


--
-- Name: ix_users_outlet_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_users_outlet_id ON public.users USING btree (outlet_id);


--
-- Name: ix_users_phone; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_users_phone ON public.users USING btree (phone);


--
-- Name: ix_users_tenant_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_users_tenant_id ON public.users USING btree (tenant_id);


--
-- Name: restaurant_stock_ledger trg_stock_ledger_immutable; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_stock_ledger_immutable BEFORE DELETE OR UPDATE ON public.restaurant_stock_ledger FOR EACH ROW EXECUTE FUNCTION public.trg_prevent_stock_ledger_mutation();


--
-- Name: distributors distributors_shop_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.distributors
    ADD CONSTRAINT distributors_shop_id_fkey FOREIGN KEY (shop_id) REFERENCES public.shops(id) ON DELETE SET NULL;


--
-- Name: hardware_orders hardware_orders_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hardware_orders
    ADD CONSTRAINT hardware_orders_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.restaurant_outlets(id) ON DELETE SET NULL;


--
-- Name: hardware_orders hardware_orders_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hardware_orders
    ADD CONSTRAINT hardware_orders_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.hardware_products(id) ON DELETE RESTRICT;


--
-- Name: restaurant_audit_events restaurant_audit_events_actor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_audit_events
    ADD CONSTRAINT restaurant_audit_events_actor_id_fkey FOREIGN KEY (actor_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: restaurant_audit_events restaurant_audit_events_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_audit_events
    ADD CONSTRAINT restaurant_audit_events_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.restaurant_outlets(id) ON DELETE CASCADE;


--
-- Name: restaurant_crm_notifications restaurant_crm_notifications_customer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_crm_notifications
    ADD CONSTRAINT restaurant_crm_notifications_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES public.restaurant_customers(id) ON DELETE CASCADE;


--
-- Name: restaurant_crm_notifications restaurant_crm_notifications_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_crm_notifications
    ADD CONSTRAINT restaurant_crm_notifications_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.restaurant_outlets(id) ON DELETE CASCADE;


--
-- Name: restaurant_customer_ledger restaurant_customer_ledger_customer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_customer_ledger
    ADD CONSTRAINT restaurant_customer_ledger_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES public.restaurant_customers(id) ON DELETE CASCADE;


--
-- Name: restaurant_customer_ledger restaurant_customer_ledger_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_customer_ledger
    ADD CONSTRAINT restaurant_customer_ledger_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.restaurant_orders(id) ON DELETE SET NULL;


--
-- Name: restaurant_customer_ledger restaurant_customer_ledger_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_customer_ledger
    ADD CONSTRAINT restaurant_customer_ledger_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.restaurant_outlets(id) ON DELETE CASCADE;


--
-- Name: restaurant_customers restaurant_customers_home_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_customers
    ADD CONSTRAINT restaurant_customers_home_outlet_id_fkey FOREIGN KEY (home_outlet_id) REFERENCES public.restaurant_outlets(id) ON DELETE SET NULL;


--
-- Name: restaurant_customers restaurant_customers_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_customers
    ADD CONSTRAINT restaurant_customers_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.restaurant_outlets(id) ON DELETE CASCADE;


--
-- Name: restaurant_grn_items restaurant_grn_items_grn_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_grn_items
    ADD CONSTRAINT restaurant_grn_items_grn_id_fkey FOREIGN KEY (grn_id) REFERENCES public.restaurant_grn(id) ON DELETE CASCADE;


--
-- Name: restaurant_grn_items restaurant_grn_items_ingredient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_grn_items
    ADD CONSTRAINT restaurant_grn_items_ingredient_id_fkey FOREIGN KEY (ingredient_id) REFERENCES public.restaurant_ingredients(id) ON DELETE RESTRICT;


--
-- Name: restaurant_grn_items restaurant_grn_items_po_item_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_grn_items
    ADD CONSTRAINT restaurant_grn_items_po_item_id_fkey FOREIGN KEY (po_item_id) REFERENCES public.restaurant_purchase_order_items(id) ON DELETE SET NULL;


--
-- Name: restaurant_grn restaurant_grn_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_grn
    ADD CONSTRAINT restaurant_grn_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.restaurant_outlets(id) ON DELETE CASCADE;


--
-- Name: restaurant_grn restaurant_grn_po_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_grn
    ADD CONSTRAINT restaurant_grn_po_id_fkey FOREIGN KEY (po_id) REFERENCES public.restaurant_purchase_orders(id) ON DELETE SET NULL;


--
-- Name: restaurant_grn restaurant_grn_received_by_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_grn
    ADD CONSTRAINT restaurant_grn_received_by_id_fkey FOREIGN KEY (received_by_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: restaurant_grn restaurant_grn_supplier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_grn
    ADD CONSTRAINT restaurant_grn_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES public.restaurant_suppliers(id) ON DELETE RESTRICT;


--
-- Name: restaurant_ingredient_categories restaurant_ingredient_categories_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_ingredient_categories
    ADD CONSTRAINT restaurant_ingredient_categories_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.restaurant_outlets(id) ON DELETE CASCADE;


--
-- Name: restaurant_ingredients restaurant_ingredients_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_ingredients
    ADD CONSTRAINT restaurant_ingredients_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.restaurant_ingredient_categories(id) ON DELETE SET NULL;


--
-- Name: restaurant_ingredients restaurant_ingredients_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_ingredients
    ADD CONSTRAINT restaurant_ingredients_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.restaurant_outlets(id) ON DELETE CASCADE;


--
-- Name: restaurant_ingredients restaurant_ingredients_primary_supplier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_ingredients
    ADD CONSTRAINT restaurant_ingredients_primary_supplier_id_fkey FOREIGN KEY (primary_supplier_id) REFERENCES public.restaurant_suppliers(id) ON DELETE SET NULL;


--
-- Name: restaurant_kitchen_events restaurant_kitchen_events_actor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_kitchen_events
    ADD CONSTRAINT restaurant_kitchen_events_actor_id_fkey FOREIGN KEY (actor_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: restaurant_kitchen_events restaurant_kitchen_events_ticket_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_kitchen_events
    ADD CONSTRAINT restaurant_kitchen_events_ticket_id_fkey FOREIGN KEY (ticket_id) REFERENCES public.restaurant_kitchen_tickets(id) ON DELETE CASCADE;


--
-- Name: restaurant_kitchen_ticket_items restaurant_kitchen_ticket_items_order_line_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_kitchen_ticket_items
    ADD CONSTRAINT restaurant_kitchen_ticket_items_order_line_id_fkey FOREIGN KEY (order_line_id) REFERENCES public.restaurant_order_lines(id) ON DELETE CASCADE;


--
-- Name: restaurant_kitchen_ticket_items restaurant_kitchen_ticket_items_ticket_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_kitchen_ticket_items
    ADD CONSTRAINT restaurant_kitchen_ticket_items_ticket_id_fkey FOREIGN KEY (ticket_id) REFERENCES public.restaurant_kitchen_tickets(id) ON DELETE CASCADE;


--
-- Name: restaurant_kitchen_tickets restaurant_kitchen_tickets_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_kitchen_tickets
    ADD CONSTRAINT restaurant_kitchen_tickets_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.restaurant_orders(id) ON DELETE CASCADE;


--
-- Name: restaurant_kitchen_tickets restaurant_kitchen_tickets_server_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_kitchen_tickets
    ADD CONSTRAINT restaurant_kitchen_tickets_server_user_id_fkey FOREIGN KEY (server_user_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: restaurant_loyalty_rules restaurant_loyalty_rules_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_loyalty_rules
    ADD CONSTRAINT restaurant_loyalty_rules_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.restaurant_outlets(id) ON DELETE CASCADE;


--
-- Name: restaurant_menu_categories restaurant_menu_categories_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_menu_categories
    ADD CONSTRAINT restaurant_menu_categories_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.restaurant_outlets(id) ON DELETE CASCADE;


--
-- Name: restaurant_menu_items restaurant_menu_items_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_menu_items
    ADD CONSTRAINT restaurant_menu_items_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.restaurant_menu_categories(id) ON DELETE SET NULL;


--
-- Name: restaurant_menu_items restaurant_menu_items_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_menu_items
    ADD CONSTRAINT restaurant_menu_items_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.restaurant_outlets(id) ON DELETE CASCADE;


--
-- Name: restaurant_modifier_groups restaurant_modifier_groups_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_modifier_groups
    ADD CONSTRAINT restaurant_modifier_groups_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.restaurant_outlets(id) ON DELETE CASCADE;


--
-- Name: restaurant_order_lines restaurant_order_lines_item_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_order_lines
    ADD CONSTRAINT restaurant_order_lines_item_id_fkey FOREIGN KEY (item_id) REFERENCES public.restaurant_menu_items(id) ON DELETE SET NULL;


--
-- Name: restaurant_order_lines restaurant_order_lines_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_order_lines
    ADD CONSTRAINT restaurant_order_lines_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.restaurant_orders(id) ON DELETE CASCADE;


--
-- Name: restaurant_orders restaurant_orders_customer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_orders
    ADD CONSTRAINT restaurant_orders_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES public.restaurant_customers(id) ON DELETE SET NULL;


--
-- Name: restaurant_orders restaurant_orders_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_orders
    ADD CONSTRAINT restaurant_orders_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.restaurant_outlets(id) ON DELETE CASCADE;


--
-- Name: restaurant_orders restaurant_orders_shift_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_orders
    ADD CONSTRAINT restaurant_orders_shift_id_fkey FOREIGN KEY (shift_id) REFERENCES public.restaurant_shifts(id) ON DELETE SET NULL;


--
-- Name: restaurant_orders restaurant_orders_table_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_orders
    ADD CONSTRAINT restaurant_orders_table_id_fkey FOREIGN KEY (table_id) REFERENCES public.restaurant_tables(id) ON DELETE SET NULL;


--
-- Name: restaurant_orders restaurant_orders_waiter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_orders
    ADD CONSTRAINT restaurant_orders_waiter_id_fkey FOREIGN KEY (waiter_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: restaurant_outlets restaurant_outlets_shop_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_outlets
    ADD CONSTRAINT restaurant_outlets_shop_id_fkey FOREIGN KEY (shop_id) REFERENCES public.shops(id) ON DELETE SET NULL;


--
-- Name: restaurant_purchase_order_items restaurant_purchase_order_items_ingredient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_purchase_order_items
    ADD CONSTRAINT restaurant_purchase_order_items_ingredient_id_fkey FOREIGN KEY (ingredient_id) REFERENCES public.restaurant_ingredients(id) ON DELETE RESTRICT;


--
-- Name: restaurant_purchase_order_items restaurant_purchase_order_items_po_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_purchase_order_items
    ADD CONSTRAINT restaurant_purchase_order_items_po_id_fkey FOREIGN KEY (po_id) REFERENCES public.restaurant_purchase_orders(id) ON DELETE CASCADE;


--
-- Name: restaurant_purchase_orders restaurant_purchase_orders_approved_by_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_purchase_orders
    ADD CONSTRAINT restaurant_purchase_orders_approved_by_id_fkey FOREIGN KEY (approved_by_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: restaurant_purchase_orders restaurant_purchase_orders_created_by_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_purchase_orders
    ADD CONSTRAINT restaurant_purchase_orders_created_by_id_fkey FOREIGN KEY (created_by_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: restaurant_purchase_orders restaurant_purchase_orders_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_purchase_orders
    ADD CONSTRAINT restaurant_purchase_orders_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.restaurant_outlets(id) ON DELETE CASCADE;


--
-- Name: restaurant_purchase_orders restaurant_purchase_orders_supplier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_purchase_orders
    ADD CONSTRAINT restaurant_purchase_orders_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES public.restaurant_suppliers(id) ON DELETE RESTRICT;


--
-- Name: restaurant_recipes restaurant_recipes_item_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_recipes
    ADD CONSTRAINT restaurant_recipes_item_id_fkey FOREIGN KEY (item_id) REFERENCES public.restaurant_menu_items(id) ON DELETE CASCADE;


--
-- Name: restaurant_recipes restaurant_recipes_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_recipes
    ADD CONSTRAINT restaurant_recipes_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.restaurant_outlets(id) ON DELETE CASCADE;


--
-- Name: restaurant_recipes restaurant_recipes_produced_ingredient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_recipes
    ADD CONSTRAINT restaurant_recipes_produced_ingredient_id_fkey FOREIGN KEY (produced_ingredient_id) REFERENCES public.restaurant_ingredients(id) ON DELETE SET NULL;


--
-- Name: restaurant_refunds restaurant_refunds_authorized_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_refunds
    ADD CONSTRAINT restaurant_refunds_authorized_by_fkey FOREIGN KEY (authorized_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: restaurant_refunds restaurant_refunds_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_refunds
    ADD CONSTRAINT restaurant_refunds_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.restaurant_orders(id) ON DELETE CASCADE;


--
-- Name: restaurant_refunds restaurant_refunds_tender_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_refunds
    ADD CONSTRAINT restaurant_refunds_tender_id_fkey FOREIGN KEY (tender_id) REFERENCES public.restaurant_tenders(id) ON DELETE CASCADE;


--
-- Name: restaurant_shifts restaurant_shifts_cashier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_shifts
    ADD CONSTRAINT restaurant_shifts_cashier_id_fkey FOREIGN KEY (cashier_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: restaurant_shifts restaurant_shifts_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_shifts
    ADD CONSTRAINT restaurant_shifts_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.restaurant_outlets(id) ON DELETE CASCADE;


--
-- Name: restaurant_stock_audit_items restaurant_stock_audit_items_audit_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_stock_audit_items
    ADD CONSTRAINT restaurant_stock_audit_items_audit_id_fkey FOREIGN KEY (audit_id) REFERENCES public.restaurant_stock_audits(id) ON DELETE CASCADE;


--
-- Name: restaurant_stock_audit_items restaurant_stock_audit_items_ingredient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_stock_audit_items
    ADD CONSTRAINT restaurant_stock_audit_items_ingredient_id_fkey FOREIGN KEY (ingredient_id) REFERENCES public.restaurant_ingredients(id) ON DELETE CASCADE;


--
-- Name: restaurant_stock_audits restaurant_stock_audits_auditor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_stock_audits
    ADD CONSTRAINT restaurant_stock_audits_auditor_id_fkey FOREIGN KEY (auditor_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: restaurant_stock_audits restaurant_stock_audits_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_stock_audits
    ADD CONSTRAINT restaurant_stock_audits_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.restaurant_outlets(id) ON DELETE CASCADE;


--
-- Name: restaurant_stock_ledger restaurant_stock_ledger_actor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_stock_ledger
    ADD CONSTRAINT restaurant_stock_ledger_actor_id_fkey FOREIGN KEY (actor_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: restaurant_stock_ledger restaurant_stock_ledger_ingredient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_stock_ledger
    ADD CONSTRAINT restaurant_stock_ledger_ingredient_id_fkey FOREIGN KEY (ingredient_id) REFERENCES public.restaurant_ingredients(id) ON DELETE CASCADE;


--
-- Name: restaurant_stock_ledger restaurant_stock_ledger_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_stock_ledger
    ADD CONSTRAINT restaurant_stock_ledger_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.restaurant_outlets(id) ON DELETE CASCADE;


--
-- Name: restaurant_stock_transfer_items restaurant_stock_transfer_items_destination_ingredient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_stock_transfer_items
    ADD CONSTRAINT restaurant_stock_transfer_items_destination_ingredient_id_fkey FOREIGN KEY (destination_ingredient_id) REFERENCES public.restaurant_ingredients(id) ON DELETE SET NULL;


--
-- Name: restaurant_stock_transfer_items restaurant_stock_transfer_items_ingredient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_stock_transfer_items
    ADD CONSTRAINT restaurant_stock_transfer_items_ingredient_id_fkey FOREIGN KEY (ingredient_id) REFERENCES public.restaurant_ingredients(id) ON DELETE RESTRICT;


--
-- Name: restaurant_stock_transfer_items restaurant_stock_transfer_items_transfer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_stock_transfer_items
    ADD CONSTRAINT restaurant_stock_transfer_items_transfer_id_fkey FOREIGN KEY (transfer_id) REFERENCES public.restaurant_stock_transfers(id) ON DELETE CASCADE;


--
-- Name: restaurant_stock_transfers restaurant_stock_transfers_dispatched_by_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_stock_transfers
    ADD CONSTRAINT restaurant_stock_transfers_dispatched_by_id_fkey FOREIGN KEY (dispatched_by_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: restaurant_stock_transfers restaurant_stock_transfers_from_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_stock_transfers
    ADD CONSTRAINT restaurant_stock_transfers_from_outlet_id_fkey FOREIGN KEY (from_outlet_id) REFERENCES public.restaurant_outlets(id) ON DELETE CASCADE;


--
-- Name: restaurant_stock_transfers restaurant_stock_transfers_initiated_by_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_stock_transfers
    ADD CONSTRAINT restaurant_stock_transfers_initiated_by_id_fkey FOREIGN KEY (initiated_by_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: restaurant_stock_transfers restaurant_stock_transfers_received_by_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_stock_transfers
    ADD CONSTRAINT restaurant_stock_transfers_received_by_id_fkey FOREIGN KEY (received_by_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: restaurant_stock_transfers restaurant_stock_transfers_to_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_stock_transfers
    ADD CONSTRAINT restaurant_stock_transfers_to_outlet_id_fkey FOREIGN KEY (to_outlet_id) REFERENCES public.restaurant_outlets(id) ON DELETE CASCADE;


--
-- Name: restaurant_suppliers restaurant_suppliers_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_suppliers
    ADD CONSTRAINT restaurant_suppliers_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.restaurant_outlets(id) ON DELETE CASCADE;


--
-- Name: restaurant_tables restaurant_tables_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_tables
    ADD CONSTRAINT restaurant_tables_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.restaurant_outlets(id) ON DELETE CASCADE;


--
-- Name: restaurant_tenders restaurant_tenders_cashier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_tenders
    ADD CONSTRAINT restaurant_tenders_cashier_id_fkey FOREIGN KEY (cashier_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: restaurant_tenders restaurant_tenders_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_tenders
    ADD CONSTRAINT restaurant_tenders_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.restaurant_orders(id) ON DELETE CASCADE;


--
-- Name: shop_settings shop_settings_shop_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.shop_settings
    ADD CONSTRAINT shop_settings_shop_id_fkey FOREIGN KEY (shop_id) REFERENCES public.shops(id);


--
-- Name: subscription_payments subscription_payments_subscription_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.subscription_payments
    ADD CONSTRAINT subscription_payments_subscription_id_fkey FOREIGN KEY (subscription_id) REFERENCES public.tenant_subscriptions(id) ON DELETE CASCADE;


--
-- Name: tenant_subscriptions tenant_subscriptions_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tenant_subscriptions
    ADD CONSTRAINT tenant_subscriptions_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.restaurant_outlets(id) ON DELETE SET NULL;


--
-- Name: tenant_subscriptions tenant_subscriptions_plan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tenant_subscriptions
    ADD CONSTRAINT tenant_subscriptions_plan_id_fkey FOREIGN KEY (plan_id) REFERENCES public.subscription_plans(id) ON DELETE RESTRICT;


--
-- Name: tenant_subscriptions tenant_subscriptions_purchased_by_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tenant_subscriptions
    ADD CONSTRAINT tenant_subscriptions_purchased_by_id_fkey FOREIGN KEY (purchased_by_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- PostgreSQL database dump complete
--

\unrestrict xXHbXnXvpJ7FFTP5C6fYN7tQh0ajggYWpaN6RCtzsUfG70QD4iurZBWsonQlXbn


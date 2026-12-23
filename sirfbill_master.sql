--
-- PostgreSQL database dump
--

\restrict dTZgEfsyrK2OwgEmTfVgrfkQVJm4IrYOQfbGQmzT9JzeBmf9AuxTrw1FfDppeDg

-- Dumped from database version 17.11 (Homebrew)
-- Dumped by pg_dump version 17.11 (Homebrew)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: sirfbill_master; Type: DATABASE; Schema: -; Owner: postgres
--

CREATE DATABASE sirfbill_master WITH TEMPLATE = template0 ENCODING = 'UTF8' LOCALE_PROVIDER = libc LOCALE = 'en_US.UTF-8';


ALTER DATABASE sirfbill_master OWNER TO postgres;

\unrestrict dTZgEfsyrK2OwgEmTfVgrfkQVJm4IrYOQfbGQmzT9JzeBmf9AuxTrw1FfDppeDg
\connect sirfbill_master
\restrict dTZgEfsyrK2OwgEmTfVgrfkQVJm4IrYOQfbGQmzT9JzeBmf9AuxTrw1FfDppeDg

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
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


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: provisioning_logs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.provisioning_logs (
    id integer NOT NULL,
    tenant_id uuid,
    action character varying(100) NOT NULL,
    status character varying(30) NOT NULL,
    details text,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.provisioning_logs OWNER TO postgres;

--
-- Name: provisioning_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.provisioning_logs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.provisioning_logs_id_seq OWNER TO postgres;

--
-- Name: provisioning_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.provisioning_logs_id_seq OWNED BY public.provisioning_logs.id;


--
-- Name: tenant_migrations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.tenant_migrations (
    id integer NOT NULL,
    tenant_id uuid NOT NULL,
    status character varying(30) DEFAULT 'PENDING'::character varying NOT NULL,
    records_migrated integer DEFAULT 0,
    error_message text,
    started_at timestamp with time zone,
    completed_at timestamp with time zone
);


ALTER TABLE public.tenant_migrations OWNER TO postgres;

--
-- Name: tenant_migrations_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.tenant_migrations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.tenant_migrations_id_seq OWNER TO postgres;

--
-- Name: tenant_migrations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.tenant_migrations_id_seq OWNED BY public.tenant_migrations.id;


--
-- Name: tenants; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.tenants (
    id uuid NOT NULL,
    name character varying(255) NOT NULL,
    subdomain character varying(100) NOT NULL,
    custom_domain character varying(255),
    db_name character varying(100) NOT NULL,
    db_host character varying(100),
    db_port integer,
    is_active boolean DEFAULT true NOT NULL,
    schema_version character varying(20),
    config jsonb DEFAULT '{}'::jsonb,
    gst_applicable boolean DEFAULT false NOT NULL,
    discount_pct numeric(5,2),
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.tenants OWNER TO postgres;

--
-- Name: provisioning_logs id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.provisioning_logs ALTER COLUMN id SET DEFAULT nextval('public.provisioning_logs_id_seq'::regclass);


--
-- Name: tenant_migrations id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tenant_migrations ALTER COLUMN id SET DEFAULT nextval('public.tenant_migrations_id_seq'::regclass);


--
-- Data for Name: provisioning_logs; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.provisioning_logs (id, tenant_id, action, status, details, created_at) FROM stdin;
\.


--
-- Data for Name: tenant_migrations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.tenant_migrations (id, tenant_id, status, records_migrated, error_message, started_at, completed_at) FROM stdin;
1	9f3670ca-438f-4251-984c-8fc230826a1b	COMPLETED	2750	\N	\N	2026-12-21 15:14:21.09467+05:30
\.


--
-- Data for Name: tenants; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.tenants (id, name, subdomain, custom_domain, db_name, db_host, db_port, is_active, schema_version, config, gst_applicable, discount_pct, created_at, updated_at) FROM stdin;
9f3670ca-438f-4251-984c-8fc230826a1b	Karim's	karims	\N	sirfbill_karim_s	\N	\N	t	b2d4f6h8j0l2	{}	f	\N	2026-12-21 15:02:43.319336+05:30	2026-12-21 15:02:43.319336+05:30
\.


--
-- Name: provisioning_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.provisioning_logs_id_seq', 1, true);


--
-- Name: tenant_migrations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.tenant_migrations_id_seq', 1, true);


--
-- Name: provisioning_logs provisioning_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.provisioning_logs
    ADD CONSTRAINT provisioning_logs_pkey PRIMARY KEY (id);


--
-- Name: tenant_migrations tenant_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tenant_migrations
    ADD CONSTRAINT tenant_migrations_pkey PRIMARY KEY (id);


--
-- Name: tenants tenants_db_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tenants
    ADD CONSTRAINT tenants_db_name_key UNIQUE (db_name);


--
-- Name: tenants tenants_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tenants
    ADD CONSTRAINT tenants_pkey PRIMARY KEY (id);


--
-- Name: tenants tenants_subdomain_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tenants
    ADD CONSTRAINT tenants_subdomain_key UNIQUE (subdomain);


--
-- Name: tenant_migrations tenant_migrations_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tenant_migrations
    ADD CONSTRAINT tenant_migrations_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.tenants(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict dTZgEfsyrK2OwgEmTfVgrfkQVJm4IrYOQfbGQmzT9JzeBmf9AuxTrw1FfDppeDg


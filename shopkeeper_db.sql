--
-- PostgreSQL database dump
--

\restrict 2RwYshk1HKnvFjEEGKRZJWtDW9AK748GLkgixp0RIzk2aSRcGdCnyAqkbkKIbX8

-- Dumped from database version 17.6
-- Dumped by pg_dump version 17.6

-- Started on 2026-07-05 13:56:04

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
-- TOC entry 247 (class 1255 OID 25029)
-- Name: update_all_stocks_total_quantity(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.update_all_stocks_total_quantity() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    -- For INSERT or UPDATE:
    IF (TG_OP = 'INSERT' OR TG_OP = 'UPDATE') THEN
        UPDATE all_stocks
        SET total_quantity_in_stock = (
            SELECT COALESCE(SUM(quantity_in_lot), 0)
            FROM stock_lots
            WHERE product_id = NEW.product_id
        )
        WHERE id = NEW.product_id;
        RETURN NEW;
    END IF;

    -- For DELETE:
    IF (TG_OP = 'DELETE') THEN
        UPDATE all_stocks
        SET total_quantity_in_stock = (
            SELECT COALESCE(SUM(quantity_in_lot), 0)
            FROM stock_lots
            WHERE product_id = OLD.product_id
        )
        WHERE id = OLD.product_id;
        RETURN OLD;
    END IF;

    RETURN NULL; -- Should not be reached
END;
$$;


ALTER FUNCTION public.update_all_stocks_total_quantity() OWNER TO postgres;

--
-- TOC entry 259 (class 1255 OID 32773)
-- Name: update_last_cost(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.update_last_cost() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    UPDATE all_stocks
    SET last_cost_price = NEW.cost_per_unit
    WHERE id = NEW.product_id;
    
    RETURN NEW;
END;
$$;


ALTER FUNCTION public.update_last_cost() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 232 (class 1259 OID 24887)
-- Name: all_stocks; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.all_stocks (
    id integer NOT NULL,
    name text NOT NULL,
    generic_name text,
    serial_number text,
    unit_selling_price numeric(10,2) NOT NULL,
    reorder_level integer NOT NULL,
    description text,
    total_quantity_in_stock integer DEFAULT 0 NOT NULL,
    entry_date timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    last_updated_date timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    user_id integer NOT NULL,
    unit_id integer NOT NULL,
    category_id integer DEFAULT 0,
    company_id integer DEFAULT 0,
    last_cost_price numeric(10,2),
    barcode character varying(50),
    CONSTRAINT all_stocks_total_quantity_in_stock_check CHECK ((total_quantity_in_stock >= 0))
);


ALTER TABLE public.all_stocks OWNER TO postgres;

--
-- TOC entry 231 (class 1259 OID 24886)
-- Name: all_stocks_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.all_stocks_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.all_stocks_id_seq OWNER TO postgres;

--
-- TOC entry 5018 (class 0 OID 0)
-- Dependencies: 231
-- Name: all_stocks_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.all_stocks_id_seq OWNED BY public.all_stocks.id;


--
-- TOC entry 245 (class 1259 OID 40960)
-- Name: banks; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.banks (
    id integer NOT NULL,
    bank_name character varying(55) NOT NULL,
    account_number bigint
);


ALTER TABLE public.banks OWNER TO postgres;

--
-- TOC entry 246 (class 1259 OID 40969)
-- Name: banks_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.banks ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.banks_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 222 (class 1259 OID 24830)
-- Name: categories; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.categories (
    id integer NOT NULL,
    name text NOT NULL
);


ALTER TABLE public.categories OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 24829)
-- Name: categories_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.categories_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.categories_id_seq OWNER TO postgres;

--
-- TOC entry 5019 (class 0 OID 0)
-- Dependencies: 221
-- Name: categories_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.categories_id_seq OWNED BY public.categories.id;


--
-- TOC entry 226 (class 1259 OID 24852)
-- Name: companies; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.companies (
    id integer NOT NULL,
    name text NOT NULL
);


ALTER TABLE public.companies OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 24851)
-- Name: companies_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.companies_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.companies_id_seq OWNER TO postgres;

--
-- TOC entry 5020 (class 0 OID 0)
-- Dependencies: 225
-- Name: companies_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.companies_id_seq OWNED BY public.companies.id;


--
-- TOC entry 230 (class 1259 OID 24878)
-- Name: customers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.customers (
    id integer NOT NULL,
    name text NOT NULL,
    phone_number text,
    address text,
    email text,
    customer_notes text
);


ALTER TABLE public.customers OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 24877)
-- Name: customers_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.customers_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.customers_id_seq OWNER TO postgres;

--
-- TOC entry 5021 (class 0 OID 0)
-- Dependencies: 229
-- Name: customers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.customers_id_seq OWNED BY public.customers.id;


--
-- TOC entry 228 (class 1259 OID 24863)
-- Name: expenses; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.expenses (
    id integer NOT NULL,
    amount numeric(10,2) NOT NULL,
    description text NOT NULL,
    date date DEFAULT CURRENT_DATE,
    user_id integer
);


ALTER TABLE public.expenses OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 24862)
-- Name: expenses_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.expenses_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.expenses_id_seq OWNER TO postgres;

--
-- TOC entry 5022 (class 0 OID 0)
-- Dependencies: 227
-- Name: expenses_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.expenses_id_seq OWNED BY public.expenses.id;


--
-- TOC entry 236 (class 1259 OID 24939)
-- Name: purchase_line_items; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.purchase_line_items (
    id integer NOT NULL,
    product_id integer NOT NULL,
    lot_id integer,
    quantity_purchased integer NOT NULL,
    cost_per_unit numeric(10,2) NOT NULL,
    purchase_date timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    purchase_id integer
);


ALTER TABLE public.purchase_line_items OWNER TO postgres;

--
-- TOC entry 244 (class 1259 OID 32783)
-- Name: purchases; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.purchases (
    id integer NOT NULL,
    total_amount integer NOT NULL,
    date timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    supplier_id integer,
    user_id integer
);


ALTER TABLE public.purchases OWNER TO postgres;

--
-- TOC entry 235 (class 1259 OID 24938)
-- Name: purchases_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.purchases_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.purchases_id_seq OWNER TO postgres;

--
-- TOC entry 5023 (class 0 OID 0)
-- Dependencies: 235
-- Name: purchases_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.purchases_id_seq OWNED BY public.purchase_line_items.id;


--
-- TOC entry 243 (class 1259 OID 32782)
-- Name: purchases_id_seq1; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.purchases_id_seq1
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.purchases_id_seq1 OWNER TO postgres;

--
-- TOC entry 5024 (class 0 OID 0)
-- Dependencies: 243
-- Name: purchases_id_seq1; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.purchases_id_seq1 OWNED BY public.purchases.id;


--
-- TOC entry 240 (class 1259 OID 24982)
-- Name: sale_line_items; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.sale_line_items (
    id integer NOT NULL,
    sale_id integer NOT NULL,
    product_id integer NOT NULL,
    lot_id integer,
    quantity_sold integer NOT NULL,
    selling_price_per_unit numeric(10,2) NOT NULL,
    cost_at_sale numeric(10,2) NOT NULL,
    CONSTRAINT sale_line_items_quantity_sold_check CHECK ((quantity_sold > 0))
);


ALTER TABLE public.sale_line_items OWNER TO postgres;

--
-- TOC entry 239 (class 1259 OID 24981)
-- Name: sale_line_items_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.sale_line_items_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.sale_line_items_id_seq OWNER TO postgres;

--
-- TOC entry 5025 (class 0 OID 0)
-- Dependencies: 239
-- Name: sale_line_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.sale_line_items_id_seq OWNED BY public.sale_line_items.id;


--
-- TOC entry 238 (class 1259 OID 24967)
-- Name: sales; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.sales (
    id integer NOT NULL,
    sale_date timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    total_amount numeric(10,2) NOT NULL,
    customer_id integer,
    user_id integer NOT NULL,
    discount_applied integer,
    pay_route character varying(55) DEFAULT 'Cash'::character varying NOT NULL,
    bank_id integer
);


ALTER TABLE public.sales OWNER TO postgres;

--
-- TOC entry 237 (class 1259 OID 24966)
-- Name: sales_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.sales_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.sales_id_seq OWNER TO postgres;

--
-- TOC entry 5026 (class 0 OID 0)
-- Dependencies: 237
-- Name: sales_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.sales_id_seq OWNED BY public.sales.id;


--
-- TOC entry 242 (class 1259 OID 25005)
-- Name: stock_changes; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.stock_changes (
    id integer NOT NULL,
    product_id integer NOT NULL,
    change_type text NOT NULL,
    quantity_change integer NOT NULL,
    new_quantity integer,
    cost_impact numeric(10,2),
    change_date timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    user_id integer NOT NULL,
    sale_id integer,
    purchase_id integer,
    lot_id integer,
    old_quantity integer
);


ALTER TABLE public.stock_changes OWNER TO postgres;

--
-- TOC entry 241 (class 1259 OID 25004)
-- Name: stock_changes_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.stock_changes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.stock_changes_id_seq OWNER TO postgres;

--
-- TOC entry 5027 (class 0 OID 0)
-- Dependencies: 241
-- Name: stock_changes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.stock_changes_id_seq OWNED BY public.stock_changes.id;


--
-- TOC entry 234 (class 1259 OID 24924)
-- Name: stock_lots; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.stock_lots (
    lot_id integer NOT NULL,
    product_id integer NOT NULL,
    quantity_in_lot integer NOT NULL,
    cost_per_unit numeric(10,2) NOT NULL,
    expiry_date date,
    entry_date timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    last_updated_date timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    purchase_line_item_id integer,
    is_closed boolean DEFAULT false,
    CONSTRAINT stock_lots_quantity_in_lot_check CHECK ((quantity_in_lot >= 0))
);


ALTER TABLE public.stock_lots OWNER TO postgres;

--
-- TOC entry 233 (class 1259 OID 24923)
-- Name: stock_lots_lot_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.stock_lots_lot_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.stock_lots_lot_id_seq OWNER TO postgres;

--
-- TOC entry 5028 (class 0 OID 0)
-- Dependencies: 233
-- Name: stock_lots_lot_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.stock_lots_lot_id_seq OWNED BY public.stock_lots.lot_id;


--
-- TOC entry 224 (class 1259 OID 24841)
-- Name: suppliers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.suppliers (
    id integer NOT NULL,
    name text NOT NULL
);


ALTER TABLE public.suppliers OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 24840)
-- Name: suppliers_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.suppliers_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.suppliers_id_seq OWNER TO postgres;

--
-- TOC entry 5029 (class 0 OID 0)
-- Dependencies: 223
-- Name: suppliers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.suppliers_id_seq OWNED BY public.suppliers.id;


--
-- TOC entry 220 (class 1259 OID 24819)
-- Name: units; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.units (
    id integer NOT NULL,
    name text NOT NULL
);


ALTER TABLE public.units OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 24818)
-- Name: units_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.units_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.units_id_seq OWNER TO postgres;

--
-- TOC entry 5030 (class 0 OID 0)
-- Dependencies: 219
-- Name: units_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.units_id_seq OWNED BY public.units.id;


--
-- TOC entry 218 (class 1259 OID 24807)
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    id integer NOT NULL,
    username text NOT NULL,
    password text NOT NULL,
    role text NOT NULL,
    theme text DEFAULT 'light'::text
);


ALTER TABLE public.users OWNER TO postgres;

--
-- TOC entry 217 (class 1259 OID 24806)
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.users_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.users_id_seq OWNER TO postgres;

--
-- TOC entry 5031 (class 0 OID 0)
-- Dependencies: 217
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- TOC entry 4777 (class 2604 OID 24890)
-- Name: all_stocks id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.all_stocks ALTER COLUMN id SET DEFAULT nextval('public.all_stocks_id_seq'::regclass);


--
-- TOC entry 4771 (class 2604 OID 24833)
-- Name: categories id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categories ALTER COLUMN id SET DEFAULT nextval('public.categories_id_seq'::regclass);


--
-- TOC entry 4773 (class 2604 OID 24855)
-- Name: companies id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.companies ALTER COLUMN id SET DEFAULT nextval('public.companies_id_seq'::regclass);


--
-- TOC entry 4776 (class 2604 OID 24881)
-- Name: customers id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customers ALTER COLUMN id SET DEFAULT nextval('public.customers_id_seq'::regclass);


--
-- TOC entry 4774 (class 2604 OID 24866)
-- Name: expenses id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.expenses ALTER COLUMN id SET DEFAULT nextval('public.expenses_id_seq'::regclass);


--
-- TOC entry 4786 (class 2604 OID 24942)
-- Name: purchase_line_items id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_line_items ALTER COLUMN id SET DEFAULT nextval('public.purchases_id_seq'::regclass);


--
-- TOC entry 4794 (class 2604 OID 32786)
-- Name: purchases id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchases ALTER COLUMN id SET DEFAULT nextval('public.purchases_id_seq1'::regclass);


--
-- TOC entry 4791 (class 2604 OID 24985)
-- Name: sale_line_items id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sale_line_items ALTER COLUMN id SET DEFAULT nextval('public.sale_line_items_id_seq'::regclass);


--
-- TOC entry 4788 (class 2604 OID 24970)
-- Name: sales id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sales ALTER COLUMN id SET DEFAULT nextval('public.sales_id_seq'::regclass);


--
-- TOC entry 4792 (class 2604 OID 25008)
-- Name: stock_changes id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_changes ALTER COLUMN id SET DEFAULT nextval('public.stock_changes_id_seq'::regclass);


--
-- TOC entry 4783 (class 2604 OID 24927)
-- Name: stock_lots lot_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_lots ALTER COLUMN lot_id SET DEFAULT nextval('public.stock_lots_lot_id_seq'::regclass);


--
-- TOC entry 4772 (class 2604 OID 24844)
-- Name: suppliers id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.suppliers ALTER COLUMN id SET DEFAULT nextval('public.suppliers_id_seq'::regclass);


--
-- TOC entry 4770 (class 2604 OID 24822)
-- Name: units id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.units ALTER COLUMN id SET DEFAULT nextval('public.units_id_seq'::regclass);


--
-- TOC entry 4768 (class 2604 OID 24810)
-- Name: users id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- TOC entry 4824 (class 2606 OID 57356)
-- Name: all_stocks all_stocks_barcode_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.all_stocks
    ADD CONSTRAINT all_stocks_barcode_key UNIQUE (barcode);


--
-- TOC entry 4826 (class 2606 OID 24900)
-- Name: all_stocks all_stocks_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.all_stocks
    ADD CONSTRAINT all_stocks_pkey PRIMARY KEY (id);


--
-- TOC entry 4828 (class 2606 OID 24902)
-- Name: all_stocks all_stocks_serial_number_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.all_stocks
    ADD CONSTRAINT all_stocks_serial_number_key UNIQUE (serial_number);


--
-- TOC entry 4842 (class 2606 OID 40964)
-- Name: banks banks_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.banks
    ADD CONSTRAINT banks_pkey PRIMARY KEY (id);


--
-- TOC entry 4808 (class 2606 OID 24839)
-- Name: categories categories_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_name_key UNIQUE (name);


--
-- TOC entry 4810 (class 2606 OID 24837)
-- Name: categories categories_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (id);


--
-- TOC entry 4816 (class 2606 OID 24861)
-- Name: companies companies_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.companies
    ADD CONSTRAINT companies_name_key UNIQUE (name);


--
-- TOC entry 4818 (class 2606 OID 24859)
-- Name: companies companies_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.companies
    ADD CONSTRAINT companies_pkey PRIMARY KEY (id);


--
-- TOC entry 4822 (class 2606 OID 24885)
-- Name: customers customers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT customers_pkey PRIMARY KEY (id);


--
-- TOC entry 4820 (class 2606 OID 24871)
-- Name: expenses expenses_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_pkey PRIMARY KEY (id);


--
-- TOC entry 4832 (class 2606 OID 24945)
-- Name: purchase_line_items purchases_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_line_items
    ADD CONSTRAINT purchases_pkey PRIMARY KEY (id);


--
-- TOC entry 4840 (class 2606 OID 32788)
-- Name: purchases purchases_pkey1; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchases
    ADD CONSTRAINT purchases_pkey1 PRIMARY KEY (id);


--
-- TOC entry 4836 (class 2606 OID 24988)
-- Name: sale_line_items sale_line_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sale_line_items
    ADD CONSTRAINT sale_line_items_pkey PRIMARY KEY (id);


--
-- TOC entry 4834 (class 2606 OID 24975)
-- Name: sales sales_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sales
    ADD CONSTRAINT sales_pkey PRIMARY KEY (id);


--
-- TOC entry 4838 (class 2606 OID 25013)
-- Name: stock_changes stock_changes_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_changes
    ADD CONSTRAINT stock_changes_pkey PRIMARY KEY (id);


--
-- TOC entry 4830 (class 2606 OID 24932)
-- Name: stock_lots stock_lots_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_lots
    ADD CONSTRAINT stock_lots_pkey PRIMARY KEY (lot_id);


--
-- TOC entry 4812 (class 2606 OID 24850)
-- Name: suppliers suppliers_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.suppliers
    ADD CONSTRAINT suppliers_name_key UNIQUE (name);


--
-- TOC entry 4814 (class 2606 OID 24848)
-- Name: suppliers suppliers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.suppliers
    ADD CONSTRAINT suppliers_pkey PRIMARY KEY (id);


--
-- TOC entry 4804 (class 2606 OID 24828)
-- Name: units units_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.units
    ADD CONSTRAINT units_name_key UNIQUE (name);


--
-- TOC entry 4806 (class 2606 OID 24826)
-- Name: units units_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.units
    ADD CONSTRAINT units_pkey PRIMARY KEY (id);


--
-- TOC entry 4800 (class 2606 OID 24815)
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- TOC entry 4802 (class 2606 OID 24817)
-- Name: users users_username_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_username_key UNIQUE (username);


--
-- TOC entry 4864 (class 2620 OID 25032)
-- Name: stock_lots trg_update_all_stocks_total_on_delete; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_update_all_stocks_total_on_delete AFTER DELETE ON public.stock_lots FOR EACH ROW EXECUTE FUNCTION public.update_all_stocks_total_quantity();


--
-- TOC entry 4865 (class 2620 OID 25030)
-- Name: stock_lots trg_update_all_stocks_total_on_insert; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_update_all_stocks_total_on_insert AFTER INSERT ON public.stock_lots FOR EACH ROW EXECUTE FUNCTION public.update_all_stocks_total_quantity();


--
-- TOC entry 4866 (class 2620 OID 25031)
-- Name: stock_lots trg_update_all_stocks_total_on_update; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_update_all_stocks_total_on_update AFTER UPDATE OF quantity_in_lot ON public.stock_lots FOR EACH ROW EXECUTE FUNCTION public.update_all_stocks_total_quantity();


--
-- TOC entry 4867 (class 2620 OID 32774)
-- Name: stock_lots trg_update_last_cost; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_update_last_cost AFTER INSERT ON public.stock_lots FOR EACH ROW EXECUTE FUNCTION public.update_last_cost();


--
-- TOC entry 4844 (class 2606 OID 24913)
-- Name: all_stocks fk_category_product_def; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.all_stocks
    ADD CONSTRAINT fk_category_product_def FOREIGN KEY (category_id) REFERENCES public.categories(id) ON UPDATE CASCADE ON DELETE SET DEFAULT;


--
-- TOC entry 4845 (class 2606 OID 24918)
-- Name: all_stocks fk_company_product_def; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.all_stocks
    ADD CONSTRAINT fk_company_product_def FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE SET DEFAULT;


--
-- TOC entry 4858 (class 2606 OID 32814)
-- Name: stock_changes fk_lot_id; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_changes
    ADD CONSTRAINT fk_lot_id FOREIGN KEY (lot_id) REFERENCES public.stock_lots(lot_id) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- TOC entry 4850 (class 2606 OID 24951)
-- Name: purchase_line_items fk_lot_purchase; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_line_items
    ADD CONSTRAINT fk_lot_purchase FOREIGN KEY (lot_id) REFERENCES public.stock_lots(lot_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4855 (class 2606 OID 24999)
-- Name: sale_line_items fk_lot_sold; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sale_line_items
    ADD CONSTRAINT fk_lot_sold FOREIGN KEY (lot_id) REFERENCES public.stock_lots(lot_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4859 (class 2606 OID 25014)
-- Name: stock_changes fk_product_change; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_changes
    ADD CONSTRAINT fk_product_change FOREIGN KEY (product_id) REFERENCES public.all_stocks(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4848 (class 2606 OID 24933)
-- Name: stock_lots fk_product_lot; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_lots
    ADD CONSTRAINT fk_product_lot FOREIGN KEY (product_id) REFERENCES public.all_stocks(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4851 (class 2606 OID 24946)
-- Name: purchase_line_items fk_product_purchase; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_line_items
    ADD CONSTRAINT fk_product_purchase FOREIGN KEY (product_id) REFERENCES public.all_stocks(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4856 (class 2606 OID 24994)
-- Name: sale_line_items fk_product_sold; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sale_line_items
    ADD CONSTRAINT fk_product_sold FOREIGN KEY (product_id) REFERENCES public.all_stocks(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4860 (class 2606 OID 32804)
-- Name: stock_changes fk_purchase_id; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_changes
    ADD CONSTRAINT fk_purchase_id FOREIGN KEY (purchase_id) REFERENCES public.purchases(id) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- TOC entry 4849 (class 2606 OID 32799)
-- Name: stock_lots fk_purchase_line_item_id; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_lots
    ADD CONSTRAINT fk_purchase_line_item_id FOREIGN KEY (purchase_line_item_id) REFERENCES public.purchase_line_items(id) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- TOC entry 4857 (class 2606 OID 24989)
-- Name: sale_line_items fk_sale_header; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sale_line_items
    ADD CONSTRAINT fk_sale_header FOREIGN KEY (sale_id) REFERENCES public.sales(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4861 (class 2606 OID 32768)
-- Name: stock_changes fk_sale_transaction; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_changes
    ADD CONSTRAINT fk_sale_transaction FOREIGN KEY (sale_id) REFERENCES public.sales(id) ON DELETE SET NULL;


--
-- TOC entry 4846 (class 2606 OID 24908)
-- Name: all_stocks fk_unit_product_def; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.all_stocks
    ADD CONSTRAINT fk_unit_product_def FOREIGN KEY (unit_id) REFERENCES public.units(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4862 (class 2606 OID 25024)
-- Name: stock_changes fk_user_change; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_changes
    ADD CONSTRAINT fk_user_change FOREIGN KEY (user_id) REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4843 (class 2606 OID 24872)
-- Name: expenses fk_user_id; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT fk_user_id FOREIGN KEY (user_id) REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4847 (class 2606 OID 24903)
-- Name: all_stocks fk_user_product_def; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.all_stocks
    ADD CONSTRAINT fk_user_product_def FOREIGN KEY (user_id) REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4853 (class 2606 OID 24976)
-- Name: sales fk_user_sale; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sales
    ADD CONSTRAINT fk_user_sale FOREIGN KEY (user_id) REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4863 (class 2606 OID 32794)
-- Name: purchases fk_users_names; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchases
    ADD CONSTRAINT fk_users_names FOREIGN KEY (user_id) REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- TOC entry 4852 (class 2606 OID 32789)
-- Name: purchase_line_items purchase_line_items_purchase_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_line_items
    ADD CONSTRAINT purchase_line_items_purchase_id_fkey FOREIGN KEY (purchase_id) REFERENCES public.purchases(id);


--
-- TOC entry 4854 (class 2606 OID 49157)
-- Name: sales sales_bank_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sales
    ADD CONSTRAINT sales_bank_id_fkey FOREIGN KEY (bank_id) REFERENCES public.banks(id);


-- Completed on 2026-07-05 13:56:07

--
-- PostgreSQL database dump complete
--

\unrestrict 2RwYshk1HKnvFjEEGKRZJWtDW9AK748GLkgixp0RIzk2aSRcGdCnyAqkbkKIbX8


-- ==============================================================================
-- Schema Updates & Table Definitions (Merged Updates - No Wholesale)
-- ==============================================================================

-- 1. Create customer_debts Table
CREATE TABLE IF NOT EXISTS public.customer_debts (
    id SERIAL PRIMARY KEY,
    sale_id INT NOT NULL,
    customer_id INT NOT NULL,
    amount NUMERIC(10, 2) NOT NULL,
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(25) NOT NULL DEFAULT 'pending',
    CONSTRAINT chk_customer_debts_status CHECK (status IN ('pending', 'cleared')),
    CONSTRAINT fk_sale FOREIGN KEY (sale_id) REFERENCES public.sales(id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_customer FOREIGN KEY (customer_id) REFERENCES public.customers(id) ON UPDATE CASCADE ON DELETE CASCADE
);

-- 2. Trigger Function to Record Customer Debt on Credit Sale
CREATE OR REPLACE FUNCTION public.create_debt_after_sale()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.customer_debts (sale_id, customer_id, amount, status)
    VALUES (NEW.id, NEW.customer_id, NEW.total_amount, 'pending');
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_after_sale_insert ON public.sales;
CREATE TRIGGER trg_after_sale_insert
AFTER INSERT ON public.sales
FOR EACH ROW
WHEN (NEW.pay_route = 'Credit' AND NEW.customer_id IS NOT NULL)
EXECUTE FUNCTION public.create_debt_after_sale();

-- 3. Add client_sale_id to Sales Table for Idempotency
ALTER TABLE public.sales 
ADD COLUMN IF NOT EXISTS client_sale_id VARCHAR(100);

CREATE UNIQUE INDEX IF NOT EXISTS idx_sales_client_sale_id 
ON public.sales (client_sale_id) 
WHERE client_sale_id IS NOT NULL;

-- 4. Add Theme Preference and Permissions to Users Table
ALTER TABLE public.users 
ADD COLUMN IF NOT EXISTS theme VARCHAR(20) DEFAULT 'light';

ALTER TABLE public.users 
ADD COLUMN IF NOT EXISTS permissions JSONB NOT NULL DEFAULT '{"can_audit": false, "can_purchase": false, "can_discount": false, "can_view_wholesale": false}'::jsonb;

-- 5. Lot Tracking: Mark Depleted Lots as Closed Without Affecting Transaction History
ALTER TABLE public.stock_lots 
ADD COLUMN IF NOT EXISTS is_closed BOOLEAN DEFAULT FALSE;

UPDATE public.stock_lots SET is_closed = TRUE WHERE quantity_in_lot <= 0;

-- 6. Ensure lot_id in sale_line_items Can Be Nullable for Consolidated Line Items
ALTER TABLE public.sale_line_items 
ALTER COLUMN lot_id DROP NOT NULL;

-- 7. Consolidate Historical Multi-lot Transactions & Line Items into 1-to-1 Entries
DO $$
DECLARE
    r RECORD;
BEGIN
    -- A. Consolidate duplicate sale_line_items for the same sale & product
    FOR r IN (
        SELECT sale_id, product_id, MIN(id) AS keep_id,
               ARRAY_AGG(id) AS all_ids,
               SUM(quantity_sold) AS total_qty,
               SUM(cost_at_sale) AS total_cost
        FROM public.sale_line_items
        GROUP BY sale_id, product_id
        HAVING COUNT(*) > 1
    ) LOOP
        UPDATE public.sale_line_items
        SET quantity_sold = r.total_qty, cost_at_sale = r.total_cost
        WHERE id = r.keep_id;

        DELETE FROM public.sale_line_items WHERE id = ANY(r.all_ids) AND id != r.keep_id;
    END LOOP;

    -- B. Consolidate internal stock changes (Office Use, Damaged, Expired, Return, Adjustment)
    -- that were logged across multiple lots in the same operation/minute
    FOR r IN (
        SELECT 
            DATE_TRUNC('minute', change_date) AS change_minute,
            product_id,
            change_type,
            user_id,
            MIN(id) AS keep_id,
            ARRAY_AGG(id ORDER BY id ASC) AS all_ids,
            SUM(quantity_change) AS total_qty_change,
            SUM(cost_impact) AS total_cost_impact,
            MIN(new_quantity) AS final_new_qty,
            MAX(old_quantity) AS initial_old_qty
        FROM public.stock_changes
        WHERE sale_id IS NULL
        GROUP BY DATE_TRUNC('minute', change_date), product_id, change_type, user_id
        HAVING COUNT(*) > 1
    ) LOOP
        UPDATE public.stock_changes
        SET quantity_change = r.total_qty_change,
            cost_impact = r.total_cost_impact,
            new_quantity = r.final_new_qty,
            old_quantity = r.initial_old_qty,
            lot_id = NULL
        WHERE id = r.keep_id;

        DELETE FROM public.stock_changes WHERE id = ANY(r.all_ids) AND id != r.keep_id;
    END LOOP;
END $$;


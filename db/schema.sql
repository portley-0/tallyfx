\restrict dbmate

-- Dumped from database version 18.7 (Debian 18.7-1.pgdg13+5)
-- Dumped by pg_dump version 18.7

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
-- Name: core; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA core;


--
-- Name: read; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA read;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: accounts; Type: TABLE; Schema: core; Owner: -
--

CREATE TABLE core.accounts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    customer_id uuid,
    type text DEFAULT 'customer'::text NOT NULL,
    status text DEFAULT 'active'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT accounts_customer_matches_type CHECK (((type = 'customer'::text) = (customer_id IS NOT NULL))),
    CONSTRAINT accounts_status_valid CHECK ((status = ANY (ARRAY['active'::text, 'frozen'::text]))),
    CONSTRAINT accounts_type_valid CHECK ((type = ANY (ARRAY['customer'::text, 'settlement'::text, 'fx_position'::text, 'fx_revenue'::text])))
);


--
-- Name: balances; Type: TABLE; Schema: core; Owner: -
--

CREATE TABLE core.balances (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    account_id uuid NOT NULL,
    currency_code character(3) NOT NULL,
    balance bigint DEFAULT 0 NOT NULL,
    allow_negative boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT balances_non_negative CHECK ((allow_negative OR (balance >= 0)))
);


--
-- Name: currencies; Type: TABLE; Schema: core; Owner: -
--

CREATE TABLE core.currencies (
    code character(3) NOT NULL,
    decimals smallint NOT NULL,
    symbol text NOT NULL,
    CONSTRAINT currencies_code_format CHECK ((code ~ '^[A-Z]{3}$'::text)),
    CONSTRAINT currencies_decimals_range CHECK (((decimals >= 0) AND (decimals <= 4)))
);


--
-- Name: customers; Type: TABLE; Schema: core; Owner: -
--

CREATE TABLE core.customers (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: ledger_entries; Type: TABLE; Schema: core; Owner: -
--

CREATE TABLE core.ledger_entries (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    ledger_transaction_id uuid NOT NULL,
    balance_id uuid NOT NULL,
    amount bigint NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ledger_entries_amount_nonzero CHECK ((amount <> 0))
);


--
-- Name: ledger_transactions; Type: TABLE; Schema: core; Owner: -
--

CREATE TABLE core.ledger_transactions (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    type text NOT NULL,
    idempotency_key uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ledger_transactions_type_valid CHECK ((type = ANY (ARRAY['deposit'::text, 'withdrawal'::text, 'transfer'::text, 'conversion'::text])))
);


--
-- Name: schema_migrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.schema_migrations (
    version character varying NOT NULL
);


--
-- Name: accounts accounts_customer_id_key; Type: CONSTRAINT; Schema: core; Owner: -
--

ALTER TABLE ONLY core.accounts
    ADD CONSTRAINT accounts_customer_id_key UNIQUE (customer_id);


--
-- Name: accounts accounts_pkey; Type: CONSTRAINT; Schema: core; Owner: -
--

ALTER TABLE ONLY core.accounts
    ADD CONSTRAINT accounts_pkey PRIMARY KEY (id);


--
-- Name: balances balances_account_currency_unique; Type: CONSTRAINT; Schema: core; Owner: -
--

ALTER TABLE ONLY core.balances
    ADD CONSTRAINT balances_account_currency_unique UNIQUE (account_id, currency_code);


--
-- Name: balances balances_pkey; Type: CONSTRAINT; Schema: core; Owner: -
--

ALTER TABLE ONLY core.balances
    ADD CONSTRAINT balances_pkey PRIMARY KEY (id);


--
-- Name: currencies currencies_pkey; Type: CONSTRAINT; Schema: core; Owner: -
--

ALTER TABLE ONLY core.currencies
    ADD CONSTRAINT currencies_pkey PRIMARY KEY (code);


--
-- Name: customers customers_pkey; Type: CONSTRAINT; Schema: core; Owner: -
--

ALTER TABLE ONLY core.customers
    ADD CONSTRAINT customers_pkey PRIMARY KEY (id);


--
-- Name: ledger_entries ledger_entries_pkey; Type: CONSTRAINT; Schema: core; Owner: -
--

ALTER TABLE ONLY core.ledger_entries
    ADD CONSTRAINT ledger_entries_pkey PRIMARY KEY (id);


--
-- Name: ledger_transactions ledger_transactions_idempotency_key_unique; Type: CONSTRAINT; Schema: core; Owner: -
--

ALTER TABLE ONLY core.ledger_transactions
    ADD CONSTRAINT ledger_transactions_idempotency_key_unique UNIQUE (idempotency_key);


--
-- Name: ledger_transactions ledger_transactions_pkey; Type: CONSTRAINT; Schema: core; Owner: -
--

ALTER TABLE ONLY core.ledger_transactions
    ADD CONSTRAINT ledger_transactions_pkey PRIMARY KEY (id);


--
-- Name: schema_migrations schema_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.schema_migrations
    ADD CONSTRAINT schema_migrations_pkey PRIMARY KEY (version);


--
-- Name: ledger_entries_balance_id_created_at_idx; Type: INDEX; Schema: core; Owner: -
--

CREATE INDEX ledger_entries_balance_id_created_at_idx ON core.ledger_entries USING btree (balance_id, created_at);


--
-- Name: ledger_entries_ledger_transaction_id_idx; Type: INDEX; Schema: core; Owner: -
--

CREATE INDEX ledger_entries_ledger_transaction_id_idx ON core.ledger_entries USING btree (ledger_transaction_id);


--
-- Name: accounts accounts_customer_id_fkey; Type: FK CONSTRAINT; Schema: core; Owner: -
--

ALTER TABLE ONLY core.accounts
    ADD CONSTRAINT accounts_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES core.customers(id);


--
-- Name: balances balances_account_id_fkey; Type: FK CONSTRAINT; Schema: core; Owner: -
--

ALTER TABLE ONLY core.balances
    ADD CONSTRAINT balances_account_id_fkey FOREIGN KEY (account_id) REFERENCES core.accounts(id);


--
-- Name: balances balances_currency_code_fkey; Type: FK CONSTRAINT; Schema: core; Owner: -
--

ALTER TABLE ONLY core.balances
    ADD CONSTRAINT balances_currency_code_fkey FOREIGN KEY (currency_code) REFERENCES core.currencies(code);


--
-- Name: ledger_entries ledger_entries_balance_id_fkey; Type: FK CONSTRAINT; Schema: core; Owner: -
--

ALTER TABLE ONLY core.ledger_entries
    ADD CONSTRAINT ledger_entries_balance_id_fkey FOREIGN KEY (balance_id) REFERENCES core.balances(id);


--
-- Name: ledger_entries ledger_entries_ledger_transaction_id_fkey; Type: FK CONSTRAINT; Schema: core; Owner: -
--

ALTER TABLE ONLY core.ledger_entries
    ADD CONSTRAINT ledger_entries_ledger_transaction_id_fkey FOREIGN KEY (ledger_transaction_id) REFERENCES core.ledger_transactions(id);


--
-- PostgreSQL database dump complete
--

\unrestrict dbmate


--
-- Dbmate schema migrations
--

INSERT INTO public.schema_migrations (version) VALUES
    ('20261213200404'),
    ('20261215005836'),
    ('20261215195329'),
    ('20261215203205'),
    ('20261215210222');

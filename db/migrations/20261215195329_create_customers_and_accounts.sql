-- migrate:up
CREATE TABLE core.customers (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name        TEXT NOT NULL,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE core.accounts (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id UUID UNIQUE REFERENCES core.customers(id),
    type        TEXT NOT NULL DEFAULT 'customer'
        CONSTRAINT accounts_type_valid CHECK (type IN ('customer', 'settlement', 'fx_position', 'fx_revenue')),
    status      TEXT NOT NULL DEFAULT 'active'
        CONSTRAINT accounts_status_valid CHECK (status IN ('active', 'frozen')),
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT accounts_customer_matches_type
        CHECK ((type = 'customer') = (customer_id IS NOT NULL))
);

GRANT SELECT, INSERT ON TABLE core.customers TO tallyfx_core;
GRANT SELECT ON TABLE core.accounts TO tallyfx_core;
GRANT INSERT (customer_id) ON TABLE core.accounts TO tallyfx_core;
GRANT UPDATE (status) ON TABLE core.accounts TO tallyfx_core;



-- migrate:down
REVOKE UPDATE (status) ON TABLE core.accounts FROM tallyfx_core;
REVOKE INSERT (customer_id) ON TABLE core.accounts FROM tallyfx_core;
REVOKE SELECT ON TABLE core.accounts FROM tallyfx_core;
REVOKE SELECT, INSERT ON TABLE core.customers FROM tallyfx_core;

DROP TABLE core.accounts;
DROP TABLE core.customers;

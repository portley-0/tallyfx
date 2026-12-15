-- migrate:up
CREATE TABLE core.balances (
    id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    account_id     UUID NOT NULL REFERENCES core.accounts(id),
    currency_code  CHAR(3) NOT NULL REFERENCES core.currencies(code),
    balance        BIGINT NOT NULL DEFAULT 0,
    allow_negative BOOLEAN NOT NULL DEFAULT FALSE,
    created_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT balances_account_currency_unique UNIQUE (account_id, currency_code),
    CONSTRAINT balances_non_negative CHECK (allow_negative OR balance >= 0)
);

GRANT INSERT (account_id, currency_code) ON TABLE core.balances TO tallyfx_core;
GRANT SELECT ON TABLE core.balances TO tallyfx_core;
GRANT UPDATE (balance) ON TABLE core.balances TO tallyfx_core;

-- migrate:down

REVOKE UPDATE (balance) ON TABLE core.balances FROM tallyfx_core;
REVOKE SELECT ON TABLE core.balances FROM tallyfx_core;
REVOKE INSERT (account_id, currency_code) ON TABLE core.balances FROM tallyfx_core;

DROP TABLE core.balances;

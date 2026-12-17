-- migrate:up
CREATE TABLE core.ledger_transactions (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    type            TEXT NOT NULL
        CONSTRAINT ledger_transactions_type_valid CHECK (type IN ('deposit', 'withdrawal', 'transfer', 'conversion')),
    idempotency_key UUID NOT NULL
        CONSTRAINT ledger_transactions_idempotency_key_unique UNIQUE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE core.ledger_entries (
    id                    UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    ledger_transaction_id UUID NOT NULL REFERENCES core.ledger_transactions(id),
    balance_id            UUID NOT NULL REFERENCES core.balances(id),
    amount                BIGINT NOT NULL
        CONSTRAINT ledger_entries_amount_nonzero CHECK (amount <> 0),
    created_at            TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX ledger_entries_ledger_transaction_id_idx ON core.ledger_entries (ledger_transaction_id);
CREATE INDEX ledger_entries_balance_id_created_at_idx ON core.ledger_entries (balance_id, created_at);

GRANT INSERT (type, idempotency_key) ON TABLE core.ledger_transactions TO tallyfx_core;
GRANT INSERT (ledger_transaction_id, balance_id, amount) ON TABLE core.ledger_entries TO tallyfx_core;
GRANT SELECT ON TABLE core.ledger_transactions TO tallyfx_core;
GRANT SELECT ON TABLE core.ledger_entries TO tallyfx_core;

-- migrate:down
REVOKE SELECT ON TABLE core.ledger_entries FROM tallyfx_core;
REVOKE SELECT ON TABLE core.ledger_transactions FROM tallyfx_core;
REVOKE INSERT (ledger_transaction_id, balance_id, amount) ON TABLE core.ledger_entries FROM tallyfx_core;
REVOKE INSERT (type, idempotency_key) ON TABLE core.ledger_transactions FROM tallyfx_core;

DROP INDEX core.ledger_entries_balance_id_created_at_idx;
DROP INDEX core.ledger_entries_ledger_transaction_id_idx;

DROP TABLE core.ledger_entries;
DROP TABLE core.ledger_transactions;

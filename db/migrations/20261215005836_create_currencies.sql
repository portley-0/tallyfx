-- migrate:up
CREATE TABLE core.currencies (
    code     CHAR(3) PRIMARY KEY
        CONSTRAINT currencies_code_format CHECK (code ~ '^[A-Z]{3}$'),
    decimals SMALLINT NOT NULL
        CONSTRAINT currencies_decimals_range CHECK (decimals BETWEEN 0 AND 4),
    symbol   TEXT NOT NULL
);

INSERT INTO core.currencies (code, decimals, symbol) VALUES
    ('EUR', 2, '€'),
    ('GBP', 2, '£'),
    ('USD', 2, '$'),
    ('CHF', 2, 'CHF'),
    ('JPY', 0, '¥');

GRANT SELECT ON TABLE core.currencies TO tallyfx_core;

-- migrate:down
REVOKE SELECT ON TABLE core.currencies FROM tallyfx_core;

DROP TABLE core.currencies;

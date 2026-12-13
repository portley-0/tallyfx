-- migrate:up
CREATE SCHEMA core;
CREATE SCHEMA read;

CREATE ROLE tallyfx_core WITH LOGIN;
CREATE ROLE tallyfx_api WITH LOGIN;

GRANT USAGE ON SCHEMA core TO tallyfx_core;
GRANT USAGE ON SCHEMA read TO tallyfx_api;





-- migrate:down

REVOKE USAGE ON SCHEMA read FROM tallyfx_api;
REVOKE USAGE ON SCHEMA core FROM tallyfx_core;

DROP ROLE tallyfx_api;
DROP ROLE tallyfx_core;

DROP SCHEMA read;
DROP SCHEMA core;

CREATE USER identity_srv WITH PASSWORD '1234';
CREATE DATABASE "identity" 
WITH OWNER "postgres"
ENCODING 'UTF8'
LC_COLLATE = 'ru_RU.UTF-8'
LC_CTYPE = 'ru_RU.UTF-8'
TEMPLATE template0;

\c identity postgres

alter schema public owner to identity_srv;
GRANT ALL ON SCHEMA public TO identity_srv;

ALTER DEFAULT PRIVILEGES IN SCHEMA public
    GRANT SELECT, INSERT, UPDATE, DELETE ON tables TO identity_srv;

ALTER DEFAULT PRIVILEGES IN SCHEMA public
    GRANT SELECT, USAGE ON sequences TO identity_srv;
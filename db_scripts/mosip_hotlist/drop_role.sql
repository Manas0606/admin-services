-- Optional destructive cleanup; not invoked by deploy.sh.
-- Only in the intended disposable PDB, connected as SYSTEM:
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name FROM dual;
SELECT username FROM all_users WHERE username = 'hotlistuser';
-- DROP USER "hotlistuser";

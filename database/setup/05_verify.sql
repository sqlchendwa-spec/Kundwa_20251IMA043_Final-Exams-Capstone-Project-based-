
-- Script       : 05_verify.sql (Phase III - Tasks 5 & 6)

-- Configure EM Express HTTPS port using last 2 digits of student ID (5543)
ALTER SESSION SET CONTAINER = d_20251ima043_kelche_risk_db;
EXEC DBMS_XDB_CONFIG.SETHTTPSPORT(5543);

-- 1. Confirm the PDB exists and is open (READ WRITE)
SELECT name AS pdb_name, open_mode FROM v$pdbs WHERE UPPER(name) = 'D_20251IMA043_KELCHE_RISK_DB';

-- 2. Confirm kelche_admin's default and temporary tablespaces
SELECT username, default_tablespace, temporary_tablespace FROM dba_users WHERE username = 'KELCHE_ADMIN';

-- 3. Confirm data and index tablespace sizes, autoextend, and max sizes
SELECT tablespace_name, ROUND(bytes/1024/1024,2) AS size_mb, autoextensible, ROUND(maxbytes/1024/1024,2) AS max_mb
FROM dba_data_files WHERE tablespace_name IN ('FINTECH_DATA','FINTECH_IDX');

-- 4. Confirm temporary tablespace size and autoextend settings
SELECT tablespace_name, ROUND(bytes/1024/1024,2) AS size_mb, autoextensible, ROUND(maxbytes/1024/1024,2) AS max_mb
FROM dba_temp_files WHERE tablespace_name = 'FINTECH_TEMP';

-- 5. Confirm current database log mode
SELECT name AS db_name, log_mode FROM v$database;

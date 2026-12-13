-6- Script       : 03_tablespaces.sql (Phase III - Task 3)

-- Run inside the project PDB
ALTER SESSION SET CONTAINER = d_20251ima043_kelche_risk_db;

-- Data tablespace: stores all tables (starts at 100MB, grows by 10MB up to 1GB)
CREATE TABLESPACE fintech_data
  DATAFILE 'fintech_data01.dbf' SIZE 100M
  AUTOEXTEND ON NEXT 10M MAXSIZE 1G;

-- Index tablespace: stores indexes separately for faster lookups (50MB up to 500MB)
CREATE TABLESPACE fintech_idx
  DATAFILE 'fintech_idx01.dbf' SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

-- Temporary tablespace: handles sorting and joins (50MB up to 500MB)
CREATE TEMPORARY TABLESPACE fintech_temp
  TEMPFILE 'fintech_temp01.dbf' SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

-- Assign default/temporary storage and unlimited quotas to the PDB admin user
ALTER USER kelche_admin
  DEFAULT TABLESPACE fintech_data
  TEMPORARY TABLESPACE fintech_temp
  QUOTA UNLIMITED ON fintech_data
  QUOTA UNLIMITED ON fintech_idx;

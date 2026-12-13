-- Student Name : Kundwa Nkwaya Kelche
-- Student ID   : 20251IMA043
-- Group        : Group D
-- Project Name : FinTech Credit & Cash Advance Risk Management
-- Script       : 01_create_pdb.sql (Phase III - Task 1)

-- Switch to the root container so we can create a new Pluggable Database (PDB)
ALTER SESSION SET CONTAINER = CDB$ROOT;
SHOW CON_NAME;

-- Create the project PDB (28 chars <= 30-char limit) and map seed files to 'kelchedb'
CREATE PLUGGABLE DATABASE d_20251ima043_kelche_risk_db
  ADMIN USER pdb_seed_admin IDENTIFIED BY <your_password>
  FILE_NAME_CONVERT = ('pdbseed', 'kelchedb');

-- Open the PDB for read/write use and save its state so it auto-opens on restart
ALTER PLUGGABLE DATABASE d_20251ima043_kelche_risk_db OPEN;
ALTER PLUGGABLE DATABASE d_20251ima043_kelche_risk_db SAVE STATE;

-- Confirm the PDB is listed as READ WRITE
SHOW PDBS;

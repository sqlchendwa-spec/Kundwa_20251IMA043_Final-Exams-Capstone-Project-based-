-- Student Name : Kundwa Nkwaya Kelche
-- Student ID   : 20251IMA043
-- Group        : Group D
-- Project Name : FinTech Credit & Cash Advance Risk Management
-- Script       : 04_archive_log.sql (Phase III - Task 4)

-- Explanation: Why Archive Logging Cannot Be Enabled for a Single PDB
-- In Oracle Multitenant architecture, redo log groups and archived redo logs
-- belong to the entire Container Database (CDB), not to individual PDBs.
-- Every PDB inside the CDB writes its transaction changes into the same shared
-- CDB redo log stream. Enabling ARCHIVELOG mode requires SYSDBA privileges at
-- CDB$ROOT and a full CDB shutdown and restart into MOUNT mode, which affects
-- all PDBs in the container together rather than one PDB in isolation.

-- 1. Check and display the current archive log mode (safe on any server)
ALTER SESSION SET CONTAINER = CDB$ROOT;
ARCHIVE LOG LIST;
SELECT name AS db_name, log_mode FROM v$database;

-- 2. LOCAL INSTALLATION ONLY: Steps to enable ARCHIVELOG mode
-- NOTE: Only run on your personal laptop/VM; never run on a shared lab server.
/*
SHUTDOWN IMMEDIATE;
STARTUP MOUNT;
ALTER DATABASE ARCHIVELOG;
ALTER DATABASE OPEN;
ALTER PLUGGABLE DATABASE d_20251ima043_kelche_risk_db OPEN;
ARCHIVE LOG LIST;
*/


-- Script       : 02_create_user.sql (Phase III - Task 2)

-- Enter the project PDB before creating any local users
ALTER SESSION SET CONTAINER = d_20251ima043_kelche_risk_db;

-- Create the PDB admin user and grant full DBA privileges inside this PDB
CREATE USER kelche_admin IDENTIFIED BY <your_password>;
GRANT DBA TO kelche_admin;

-- Verify the active container and logged-in user
SHOW CON_NAME;
SHOW USER;

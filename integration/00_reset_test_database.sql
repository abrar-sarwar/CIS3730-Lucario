-- =====================================================================
--  CIS 3730 - Group Lucario
--  File : 00_reset_test_database.sql   *** DEVELOPMENT / TEST ONLY ***
--
--  DESTRUCTIVE.  Drops the whole cis3730_lucario database and recreates
--  it empty.  Run this ONLY against a disposable local test instance.
--  Before running, confirm you are connected to the right server:
--      SELECT @@hostname, @@port, DATABASE();
--  and that cis3730_lucario holds nothing you need.
--
--  Full test sequence (DBeaver: open each file, Execute Script = Alt+X):
--      00_reset_test_database.sql
--      01_create.sql
--      02_insert.sql
--      03_queries.sql
--      04_verify.sql
-- =====================================================================

DROP DATABASE IF EXISTS cis3730_lucario;
CREATE DATABASE cis3730_lucario
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;
USE cis3730_lucario;

-- Prove the session is in strict mode with ONLY_FULL_GROUP_BY, the same
-- settings the grader's default MySQL 8 install uses.
SELECT @@version AS MySQLVersion, @@sql_mode AS SqlMode, DATABASE() AS CurrentDatabase;

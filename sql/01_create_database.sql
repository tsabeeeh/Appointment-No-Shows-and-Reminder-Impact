/* =============================================================================
   Olist Delivery Performance and Late Orders
   01 - Database creation
   Target platform : SQL Server 2022 (compatibility level 160)
   Dataset         : Brazilian E-Commerce Public Dataset by Olist (public data)
   ============================================================================= */
IF DB_ID('NoShowOps') IS NOT NULL
    DROP DATABASE NoShowOps;
GO

CREATE DATABASE NoShowOps;
GO

ALTER DATABASE NoShowOps SET RECOVERY SIMPLE;
GO

USE NoShowOps;
GO

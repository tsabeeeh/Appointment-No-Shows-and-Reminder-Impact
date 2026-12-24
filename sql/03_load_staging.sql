/* 03 - Load the raw extract (KaggleV2-May-2016.csv, 110,527 rows). */
USE NoShowOps;
GO
TRUNCATE TABLE dbo.stg_appointments_raw;
BULK INSERT dbo.stg_appointments_raw
FROM 'C:\NoShow\KaggleV2-May-2016.csv'
WITH (FORMAT='CSV', FIRSTROW=2, FIELDTERMINATOR=',', ROWTERMINATOR='0x0a', CODEPAGE='65001', TABLOCK);
GO

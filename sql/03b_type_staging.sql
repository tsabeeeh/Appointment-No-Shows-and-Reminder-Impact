/* =============================================================================
   03b - Type the extract
   Two source quirks are handled here and documented in README:
     - Age has negative values (-1) and one value of 115; both are kept and
       banded, never silently corrected.
     - ScheduledDay carries a time and a Z suffix, AppointmentDay does not.
   ============================================================================= */
USE NoShowOps;
GO
TRUNCATE TABLE dbo.stg_appointments;
INSERT INTO dbo.stg_appointments (AppointmentId, PatientId, Gender, ScheduledAt, AppointmentDate, Age,
    Neighbourhood, Scholarship, Hypertension, Diabetes, Alcoholism, Handcap, SmsReceived, NoShow)
SELECT CAST(NULLIF(TRIM(r.AppointmentID), '') AS BIGINT),
       CAST(NULLIF(TRIM(r.PatientId), '') AS BIGINT),
       LEFT(TRIM(r.Gender), 1),
       CAST(REPLACE(NULLIF(TRIM(r.ScheduledDay), ''), 'Z', '') AS DATETIME2),
       CAST(LEFT(NULLIF(TRIM(r.AppointmentDay), ''), 10) AS DATE),
       CAST(NULLIF(TRIM(r.Age), '') AS INT),
       TRIM(r.Neighbourhood),
       CASE WHEN TRIM(r.Scholarship) = '1' THEN 1 ELSE 0 END,
       CASE WHEN TRIM(r.Hipertension) = '1' THEN 1 ELSE 0 END,
       CASE WHEN TRIM(r.Diabetes) = '1' THEN 1 ELSE 0 END,
       CASE WHEN TRIM(r.Alcoholism) = '1' THEN 1 ELSE 0 END,
       CAST(NULLIF(TRIM(r.Handcap), '') AS INT),
       CASE WHEN TRIM(r.SMS_received) = '1' THEN 1 ELSE 0 END,
       CASE WHEN TRIM(r.No_show) = 'Yes' THEN 1 ELSE 0 END
FROM dbo.stg_appointments_raw r;
GO

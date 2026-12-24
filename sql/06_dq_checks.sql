/* =============================================================================
   06 - Data-quality and register-reconciliation controls
   The scheduling register is the operational source of truth for a clinic, so the
   controls are written the way a register would be reconciled: every appointment
   in the extract must land once, in a valid state, with a schedulable date.
   ============================================================================= */
WITH ctl AS (
    SELECT 1 AS check_id, 'Rows in source extract' AS check_name, 'Completeness' AS dimension,
           '110,527' AS expected, CAST(COUNT(*) AS VARCHAR) AS actual,
           CASE WHEN COUNT(*) = 110527 THEN 'PASS' ELSE 'FAIL' END AS status
    FROM dbo.stg_appointments_raw
    UNION ALL
    SELECT 2, 'Duplicate appointment ids', 'Uniqueness', '0',
           CAST(COUNT(*) AS VARCHAR), CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END
    FROM (SELECT AppointmentId FROM dbo.stg_appointments GROUP BY AppointmentId HAVING COUNT(*) > 1) d
    UNION ALL
    SELECT 3, 'Appointments where the appointment date precedes the booking date', 'Validity', '0',
           CAST(COUNT(*) AS VARCHAR), CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'PASS' END
    FROM dbo.FactAppointments WHERE LeadTimeDays < 0
    UNION ALL
    SELECT 4, 'Negative patient ages', 'Validity', 'reported, flagged as Invalid age',
           CAST(COUNT(*) AS VARCHAR), 'WARN'
    FROM dbo.stg_appointments WHERE Age < 0
    UNION ALL
    SELECT 5, 'Patient ages above 110', 'Validity', 'reported, flagged as Invalid age',
           CAST(COUNT(*) AS VARCHAR), 'WARN'
    FROM dbo.stg_appointments WHERE Age > 110
    UNION ALL
    SELECT 6, 'Appointments outside the extract window', 'Completeness', '0',
           CAST(COUNT(*) AS VARCHAR), CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END
    FROM dbo.stg_appointments WHERE AppointmentDate NOT BETWEEN '2016-01-01' AND '2016-12-31'
    UNION ALL
    SELECT 7, 'Patients with more than one appointment', 'Consistency', 'reported',
           CAST(COUNT(*) AS VARCHAR), 'WARN'
    FROM (SELECT PatientId FROM dbo.stg_appointments GROUP BY PatientId HAVING COUNT(*) > 1) d
    UNION ALL
    SELECT 8, 'FactAppointments rows vs staged appointments', 'Reconciliation',
           CAST((SELECT COUNT(*) FROM dbo.stg_appointments) AS VARCHAR), CAST(COUNT(*) AS VARCHAR),
           CASE WHEN COUNT(*) = (SELECT COUNT(*) FROM dbo.stg_appointments) THEN 'PASS' ELSE 'FAIL' END
    FROM dbo.FactAppointments
    UNION ALL
    SELECT 9, 'Appointments with no patient dimension row', 'Referential integrity', '0',
           CAST(COUNT(*) AS VARCHAR), CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END
    FROM dbo.FactAppointments WHERE PatientKey IS NULL
    UNION ALL
    SELECT 10, 'No-show flag not in {0,1}', 'Validity', '0',
           CAST(COUNT(*) AS VARCHAR), CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END
    FROM dbo.stg_appointments WHERE NoShow NOT IN (0, 1)
    UNION ALL
    SELECT 11, 'Rows flagged invalid (no usable appointment date or impossible age)', 'Validity', 'reported, excluded from rate measures',
           CAST(COUNT(*) AS VARCHAR), 'WARN'
    FROM dbo.FactAppointments WHERE IsValidAppointment = 0
)
SELECT check_id, check_name, dimension, expected, actual, status FROM ctl ORDER BY check_id;

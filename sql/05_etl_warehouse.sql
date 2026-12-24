/* =============================================================================
   05 - ETL: staging -> warehouse
   ============================================================================= */
USE NoShowOps;
GO

/* DimDate: 2016-01-01 .. 2016-12-31 (the extract covers Apr-Jun 2016 only) */
TRUNCATE TABLE dbo.DimDate;
INSERT INTO dbo.DimDate (DateKey, FullDate, [Year], [Month], DayOfMonth, YearMonth, WeekdayName, IsWeekend)
SELECT YEAR(d.dt) * 10000 + MONTH(d.dt) * 100 + DAY(d.dt), CAST(d.dt AS DATE), YEAR(d.dt), MONTH(d.dt),
       DAY(d.dt),
       CONCAT(CAST(YEAR(d.dt) AS VARCHAR), '-', RIGHT(CONCAT('0', CAST(MONTH(d.dt) AS VARCHAR)), 2)),
       CASE d.weekday WHEN 0 THEN 'Sunday' WHEN 1 THEN 'Monday' WHEN 2 THEN 'Tuesday' WHEN 3 THEN 'Wednesday'
                      WHEN 4 THEN 'Thursday' WHEN 5 THEN 'Friday' ELSE 'Saturday' END,
       CASE WHEN d.weekday IN (0, 6) THEN 1 ELSE 0 END
FROM (
    SELECT DATEADD(day, n.n, CAST('2016-01-01' AS DATE)) AS dt,
           DATEDIFF(day, CAST('2010-01-03' AS DATE), DATEADD(day, n.n, CAST('2016-01-01' AS DATE))) % 7 AS weekday
    FROM (
        SELECT a.n + b.n * 10 + c.n * 100 AS n
        FROM (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) a(n)
        CROSS JOIN (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) b(n)
        CROSS JOIN (VALUES (0),(1),(2),(3),(4)) c(n)
    ) n
) d;
GO

/* DimPatient: age taken as the maximum recorded in the extract for that patient */
TRUNCATE TABLE dbo.DimPatient;
INSERT INTO dbo.DimPatient (PatientKey, PatientId, Gender, AgeYears, AgeBand, HasChronicCondition, OnWelfareProgram, AppointmentsInExtract)
SELECT p.PatientId, p.PatientId, MAX(p.Gender), MAX(p.Age),
       CASE WHEN MAX(p.Age) < 0 THEN 'Invalid age'
            WHEN MAX(p.Age) < 13 THEN '0-12'
            WHEN MAX(p.Age) < 26 THEN '13-25'
            WHEN MAX(p.Age) < 40 THEN '26-39'
            WHEN MAX(p.Age) < 55 THEN '40-54'
            WHEN MAX(p.Age) < 70 THEN '55-69'
            ELSE '70+' END,
       CASE WHEN MAX(p.Hypertension) = 1 OR MAX(p.Diabetes) = 1 THEN 1 ELSE 0 END,
       MAX(p.Scholarship),
       COUNT(*)
FROM dbo.stg_appointments p
GROUP BY p.PatientId;
GO

/* DimNeighbourhood */
TRUNCATE TABLE dbo.DimNeighbourhood;
INSERT INTO dbo.DimNeighbourhood (Neighbourhood, AppointmentsInExtract)
SELECT Neighbourhood, COUNT(*) FROM dbo.stg_appointments
WHERE Neighbourhood IS NOT NULL GROUP BY Neighbourhood;
GO

/* DimLeadTime */
TRUNCATE TABLE dbo.DimLeadTime;
INSERT INTO dbo.DimLeadTime (LeadTimeKey, LeadTimeBand, BandOrder) VALUES
 (1, 'Same day', 1), (2, '1-7 days', 2), (3, '8-14 days', 3), (4, '15-30 days', 4), (5, '31+ days', 5), (6, 'Negative', 6);
GO

/* FactAppointments */
TRUNCATE TABLE dbo.FactAppointments;
INSERT INTO dbo.FactAppointments (AppointmentKey, PatientKey, NeighbourhoodKey, ScheduledDateKey, AppointmentDateKey,
    LeadTimeKey, LeadTimeDays, AgeBand, Gender, SmsReceived, Scholarship, ChronicConditions, NoShow, IsValidAppointment)
SELECT a.AppointmentId, dp.PatientKey, dn.NeighbourhoodKey,
       YEAR(CAST(a.ScheduledAt AS DATE)) * 10000 + MONTH(CAST(a.ScheduledAt AS DATE)) * 100 + DAY(CAST(a.ScheduledAt AS DATE)),
       YEAR(a.AppointmentDate) * 10000 + MONTH(a.AppointmentDate) * 100 + DAY(a.AppointmentDate),
       lt.LeadTimeKey,
       DATEDIFF(day, CAST(a.ScheduledAt AS DATE), a.AppointmentDate),
       dp.AgeBand, a.Gender, a.SmsReceived, a.Scholarship,
       COALESCE(a.Hypertension, 0) + COALESCE(a.Diabetes, 0) + COALESCE(a.Alcoholism, 0),
       a.NoShow,
       CASE WHEN DATEDIFF(day, CAST(a.ScheduledAt AS DATE), a.AppointmentDate) >= 0
             AND a.Age BETWEEN 0 AND 110 AND a.AppointmentDate IS NOT NULL THEN 1 ELSE 0 END
FROM dbo.stg_appointments a
LEFT JOIN dbo.DimPatient dp ON dp.PatientId = a.PatientId
LEFT JOIN dbo.DimNeighbourhood dn ON dn.Neighbourhood = a.Neighbourhood
LEFT JOIN dbo.DimLeadTime lt ON lt.LeadTimeKey =
      CASE WHEN DATEDIFF(day, CAST(a.ScheduledAt AS DATE), a.AppointmentDate) < 0 THEN 6
           WHEN DATEDIFF(day, CAST(a.ScheduledAt AS DATE), a.AppointmentDate) = 0 THEN 1
           WHEN DATEDIFF(day, CAST(a.ScheduledAt AS DATE), a.AppointmentDate) <= 7 THEN 2
           WHEN DATEDIFF(day, CAST(a.ScheduledAt AS DATE), a.AppointmentDate) <= 14 THEN 3
           WHEN DATEDIFF(day, CAST(a.ScheduledAt AS DATE), a.AppointmentDate) <= 30 THEN 4
           ELSE 5 END;
GO

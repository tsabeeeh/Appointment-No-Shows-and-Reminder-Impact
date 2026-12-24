/* No-show rate by patient age band and welfare-program status. */
SELECT p.AgeBand,
       CASE WHEN p.OnWelfareProgram = 1 THEN 'Welfare programme' ELSE 'No welfare programme' END AS welfare,
       COUNT(*)                                                                     AS appointments,
       SUM(CASE WHEN f.NoShow = 1 THEN 1 ELSE 0 END)                                AS no_shows,
       CAST(100.0 * SUM(CASE WHEN f.NoShow = 1 THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(6,2)) AS no_show_rate_pct
FROM dbo.FactAppointments f
JOIN dbo.DimPatient p ON p.PatientKey = f.PatientKey
WHERE f.IsValidAppointment = 1
GROUP BY p.AgeBand, CASE WHEN p.OnWelfareProgram = 1 THEN 'Welfare programme' ELSE 'No welfare programme' END
ORDER BY p.AgeBand, welfare;

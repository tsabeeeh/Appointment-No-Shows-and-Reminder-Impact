/* Does the SMS reminder work? Naively, patients who received an SMS miss more
   appointments - because reminders were sent for appointments booked further
   ahead, and lead time is the real driver. This query shows the crude effect and
   the effect within each lead-time band, which is the honest comparison. */
WITH b AS (
    SELECT lt.LeadTimeBand, lt.BandOrder, f.SmsReceived, f.NoShow
    FROM dbo.FactAppointments f
    JOIN dbo.DimLeadTime lt ON lt.LeadTimeKey = f.LeadTimeKey
    WHERE f.IsValidAppointment = 1
)
SELECT 'All appointments'                                                             AS comparison,
       0                                                                              AS band_order,
       COUNT(*)                                                                       AS appointments,
       CAST(100.0 * SUM(CASE WHEN SmsReceived = 1 AND NoShow = 1 THEN 1 ELSE 0 END)
            / NULLIF(SUM(CASE WHEN SmsReceived = 1 THEN 1 ELSE 0 END), 0) AS DECIMAL(6,2))  AS no_show_with_sms_pct,
       CAST(100.0 * SUM(CASE WHEN SmsReceived = 0 AND NoShow = 1 THEN 1 ELSE 0 END)
            / NULLIF(SUM(CASE WHEN SmsReceived = 0 THEN 1 ELSE 0 END), 0) AS DECIMAL(6,2))  AS no_show_without_sms_pct
FROM b
UNION ALL
SELECT LeadTimeBand, BandOrder, COUNT(*),
       CAST(100.0 * SUM(CASE WHEN SmsReceived = 1 AND NoShow = 1 THEN 1 ELSE 0 END)
            / NULLIF(SUM(CASE WHEN SmsReceived = 1 THEN 1 ELSE 0 END), 0) AS DECIMAL(6,2)),
       CAST(100.0 * SUM(CASE WHEN SmsReceived = 0 AND NoShow = 1 THEN 1 ELSE 0 END)
            / NULLIF(SUM(CASE WHEN SmsReceived = 0 THEN 1 ELSE 0 END), 0) AS DECIMAL(6,2))
FROM b
GROUP BY LeadTimeBand, BandOrder
ORDER BY band_order;

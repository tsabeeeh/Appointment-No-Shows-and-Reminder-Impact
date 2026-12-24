/* No-show rate by booking lead time: the operational lever. */
SELECT lt.LeadTimeBand, lt.BandOrder,
       COUNT(*)                                                                     AS appointments,
       SUM(CASE WHEN f.NoShow = 1 THEN 1 ELSE 0 END)                                AS no_shows,
       CAST(100.0 * SUM(CASE WHEN f.NoShow = 1 THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(6,2)) AS no_show_rate_pct
FROM dbo.FactAppointments f
JOIN dbo.DimLeadTime lt ON lt.LeadTimeKey = f.LeadTimeKey
WHERE f.IsValidAppointment = 1
GROUP BY lt.LeadTimeBand, lt.BandOrder
ORDER BY lt.BandOrder;

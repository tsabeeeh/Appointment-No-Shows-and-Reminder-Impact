/* Capacity sizing: how many appointment slots a relative reduction in the
   no-show rate would return, by lead-time band and in total. The reduction is an
   assumption, not a forecast; it is stated as such in the README. */
WITH b AS (
    SELECT lt.LeadTimeBand, lt.BandOrder, f.NoShow
    FROM dbo.FactAppointments f
    JOIN dbo.DimLeadTime lt ON lt.LeadTimeKey = f.LeadTimeKey
    WHERE f.IsValidAppointment = 1
),
agg AS (
    SELECT LeadTimeBand, BandOrder, COUNT(*) AS appointments, SUM(CASE WHEN NoShow = 1 THEN 1 ELSE 0 END) AS no_shows
    FROM b GROUP BY LeadTimeBand, BandOrder
)
SELECT LeadTimeBand, BandOrder, appointments, no_shows,
       CAST(100.0 * no_shows / appointments AS DECIMAL(6,2))                          AS no_show_rate_pct,
       CAST(no_shows * 0.05 AS DECIMAL(10,2))                                         AS slots_recovered_5pct,
       CAST(no_shows * 0.10 AS DECIMAL(10,2))                                         AS slots_recovered_10pct,
       CAST(no_shows * 0.20 AS DECIMAL(10,2))                                         AS slots_recovered_20pct
FROM agg
UNION ALL
SELECT 'All bands', 99, SUM(appointments), SUM(no_shows),
       CAST(100.0 * SUM(no_shows) / SUM(appointments) AS DECIMAL(6,2)),
       CAST(SUM(no_shows) * 0.05 AS DECIMAL(10,2)),
       CAST(SUM(no_shows) * 0.10 AS DECIMAL(10,2)),
       CAST(SUM(no_shows) * 0.20 AS DECIMAL(10,2))
FROM agg
ORDER BY BandOrder;

/* No-show rate by neighbourhood, restricted to the 15 with the most appointments
   so that a neighbourhood with four appointments cannot top the table.
   (The limit is applied in the report layer / by the caller; the query returns
   all neighbourhoods ordered by volume so it can also be exported whole.) */
SELECT n.Neighbourhood,
       COUNT(*)                                                                     AS appointments,
       SUM(CASE WHEN f.NoShow = 1 THEN 1 ELSE 0 END)                                AS no_shows,
       CAST(100.0 * SUM(CASE WHEN f.NoShow = 1 THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(6,2)) AS no_show_rate_pct
FROM dbo.FactAppointments f
JOIN dbo.DimNeighbourhood n ON n.NeighbourhoodKey = f.NeighbourhoodKey
WHERE f.IsValidAppointment = 1
GROUP BY n.Neighbourhood
ORDER BY COUNT(*) DESC;

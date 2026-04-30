-- --------------------------------------------------------------------------------
-- QUERY 6:

WITH WatchedPerformances AS (
  SELECT 
    P.performance_id
  FROM Ticket T
  JOIN Event E         ON T.event_id     = E.event_id
  JOIN Performance P   ON E.event_id     = P.event_id
  WHERE T.visitor_id   = 100  -- 				←--------- filter to your specific visitor_id πχ 100
    AND T.is_scanned   = TRUE
)
SELECT
  WP.performance_id,
  AVG(
    (R.artist_performance_score
   + R.sound_lighting_score
   + R.stage_presence_score
   + R.organization_score
   + R.overall_impression_score)
    / 5.0
  ) AS avg_rating
FROM WatchedPerformances WP
LEFT JOIN Rating R
  ON WP.performance_id = R.performance_id
 AND R.visitor_id      = 100  -- 				←--------- filter to your specific visitor_id πχ 100
GROUP BY
  WP.performance_id
ORDER BY
  avg_rating DESC;   -- highest‑rated performances first

-- --------------------------------------------------------------------------------
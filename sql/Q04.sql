-- --------------------------------------------------------------------------------
-- QUERY 4:

SELECT
  A.artist_id,
  A.name AS artist_name,
  AVG(R.artist_performance_score)   AS avg_artist_performance_score,
  AVG(R.overall_impression_score)   AS avg_overall_impression_score
FROM Artist A
JOIN Artist_Performance AP  ON A.artist_id      = AP.artist_id
JOIN Rating R               ON AP.performance_id = R.performance_id
WHERE A.artist_id = 40 	-- 				←--------- filter to your specific artist_id πχ 40
GROUP BY
  A.artist_id,
  A.name;

-- --------------------------------------------------------------------------------
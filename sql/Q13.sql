-- --------------------------------------------------------------------------------
-- QUERY 13:

SELECT 
  A.artist_id,
  A.name AS artist_name
FROM Artist A
JOIN Artist_Performance AP    ON A.artist_id = AP.artist_id
JOIN Performance P            ON AP.performance_id = P.performance_id
JOIN Event E                  ON P.event_id = E.event_id
JOIN Festival F               ON E.festival_id = F.festival_id
JOIN Location L               ON F.location_id = L.location_id
GROUP BY 
  A.artist_id, 
  A.name
HAVING 
  COUNT(DISTINCT L.continent) >= 3;

-- --------------------------------------------------------------------------------

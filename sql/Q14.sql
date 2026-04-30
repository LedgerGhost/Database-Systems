-- --------------------------------------------------------------------------------
-- QUERY 14:

-- GenreYearCounts Counts the total appearances of a genre in a festival
WITH GenreYearCounts AS (
  SELECT
    G.genre_id,
    G.genre_name,
    F.year       AS yr,
    COUNT(*)     AS perf_count
  FROM Genre G
       JOIN Artist_Genre AG      ON G.genre_id = AG.genre_id
       JOIN Artist_Performance AP ON AG.artist_id = AP.artist_id
       JOIN Performance P        ON AP.performance_id = P.performance_id
       JOIN Event E              ON P.event_id = E.event_id
       JOIN Festival F           ON E.festival_id = F.festival_id
  GROUP BY G.genre_id, G.genre_name, F.year
  HAVING COUNT(*) >= 3
)
-- Self join GenreYearCounts to take the genres that have the same appearances in 2 consecutive years
SELECT DISTINCT
  g1.genre_id,
  g1.genre_name
FROM GenreYearCounts g1
JOIN GenreYearCounts g2
  ON g1.genre_id   = g2.genre_id     -- same genre
 AND g2.yr         = g1.yr + 1       -- consecutive year
 AND g2.perf_count = g1.perf_count   -- same count
ORDER BY  g1.genre_id ,g1.genre_name;

-- --------------------------------------------------------------------------------
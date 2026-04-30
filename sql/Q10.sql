-- --------------------------------------------------------------------------------
-- QUERY 10:

WITH PerfGenres AS (
  -- one row per (performance_id, genre_id, genre_name)
  SELECT
    AP.performance_id,
    G.genre_id,
    G.genre_name
  FROM Artist_Performance AP
  JOIN Artist_Genre    AG ON AP.artist_id = AG.artist_id
  JOIN Genre           G  ON AG.genre_id = G.genre_id
),  
PerfGenrePairs AS (
  -- for each performance, form all unordered pairs of its genres
  SELECT
    p1.genre_id   AS genre1_id,
    p1.genre_name AS genre1_name,
    p2.genre_id   AS genre2_id,
    p2.genre_name AS genre2_name
  FROM PerfGenres p1
  JOIN PerfGenres p2
    ON p1.performance_id = p2.performance_id
   AND p1.genre_id < p2.genre_id    -- unordered, avoid duplicates (i.e (x,y) - (y,x))
),  
PairCounts AS (
  -- count how many times each pair was produced (i.e. how many performances)
  SELECT
    genre1_id,
    genre1_name,
    genre2_id,
    genre2_name,
    COUNT(*) AS pair_count
  FROM PerfGenrePairs
  GROUP BY
    genre1_id, genre1_name,
    genre2_id, genre2_name
)
SELECT
  genre1_name,
  genre2_name,
  pair_count
FROM PairCounts
ORDER BY pair_count DESC
LIMIT 3;


-- --------------------------------------------------------------------------------
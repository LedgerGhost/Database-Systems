-- -----------------------------------------------------------------------
-- Query 4 εναλλακτικό Query Plan
SET SESSION optimizer_switch='hash_join=on';
EXPLAIN
SELECT    A.artist_id,
    A.name                                  AS artist_name,
    AVG(R.artist_performance_score)         AS avg_artist_performance_score,
    AVG(R.overall_impression_score)         AS avg_overall_impression_score
FROM Artist AS A
JOIN Artist_Performance AS AP
      ON AP.artist_id = A.artist_id
JOIN Rating AS R                FORCE INDEX (PRIMARY)  -- PK on (performance_id, visitor_id)
      ON R.performance_id = AP.performance_id
WHERE A.artist_id = 40
GROUP BY
      A.artist_id,
      A.name;
      
-- -----------------------------------------------------------------------
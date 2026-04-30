-- --------------------------------------------------------------------------------
-- QUERY 15:

SELECT 
    visitor_id,
    visitor_first_name,
    visitor_last_name,
    artist_name,
    total_score
FROM (
    SELECT 
        R.visitor_id, 
        AP.artist_id,
        V.first_name   AS visitor_first_name,
        V.last_name    AS visitor_last_name,
        A.name         AS artist_name,
        SUM(R.artist_performance_score + R.overall_impression_score) AS total_score
    FROM Rating R
    JOIN Visitor V ON R.visitor_id = V.visitor_id
    JOIN Artist_Performance AP ON R.performance_id = AP.performance_id
    JOIN Artist A ON AP.artist_id = A.artist_id
    GROUP BY 
        R.visitor_id,
        AP.artist_id,
        V.first_name,
        V.last_name,
        A.name
    ORDER BY 
        total_score DESC
    LIMIT 5
) AS ScoreTable;

-- --------------------------------------------------------------------------------

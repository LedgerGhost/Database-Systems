-- --------------------------------------------------------------------------------
-- QUERY 11:

WITH most_performing_artist(value) AS (
    -- Calculate the maximum number of festival participations for any artist
    SELECT 
        MAX(FestivalParticipationCount) AS most_performing_artist
    FROM (
        SELECT 
            ap.artist_id, 
            COUNT(DISTINCT e.festival_id) AS FestivalParticipationCount
        FROM Artist_Performance ap
        JOIN Performance p ON ap.performance_id = p.performance_id
        JOIN Event e ON p.event_id = e.event_id
        GROUP BY ap.artist_id
    ) AS ParticipationCounts
)
SELECT 
    ap.artist_id, 
    COUNT(DISTINCT e.festival_id) AS ParticipationCount
FROM Artist_Performance ap
JOIN Performance p ON ap.performance_id = p.performance_id
JOIN Event e ON p.event_id = e.event_id
GROUP BY ap.artist_id
HAVING ParticipationCount <= (SELECT value - 5 FROM most_performing_artist)  
ORDER BY ParticipationCount ASC;

-- --------------------------------------------------------------------------------
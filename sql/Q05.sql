-- --------------------------------------------------------------------------------
-- QUERY 5:

WITH FestivalCounts AS (
    SELECT 
        A.artist_id, 
        A.name AS artist_name, 
        COUNT(DISTINCT E.festival_id) AS festival_count
    FROM Artist A
    JOIN Artist_Performance AP ON A.artist_id = AP.artist_id
    JOIN Performance P ON AP.performance_id = P.performance_id
    JOIN Event E ON P.event_id = E.event_id
    WHERE TIMESTAMPDIFF(YEAR, A.date_of_birth, CURDATE()) < 30
    GROUP BY A.artist_id, A.name
), 
MaxFestivalCount AS (
    SELECT MAX(festival_count) AS max_participations
    FROM FestivalCounts
)
SELECT 
    FC.artist_id, 
    FC.artist_name, 
    FC.festival_count 
FROM FestivalCounts FC
JOIN MaxFestivalCount MFC ON FC.festival_count = MFC.max_participations;

-- --------------------------------------------------------------------------------
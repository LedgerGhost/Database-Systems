-- --------------------------------------------------------------------------------

-- QUERY 3: 


SELECT DISTINCT artist_id, artist_name
FROM (
    SELECT  
        A.artist_id, 
        A.name AS artist_name,
        F.festival_id,  -- Festival where the artist performed
        F.year AS festival_year  -- Festival year (optional)
    FROM Artist A
    JOIN Artist_Performance AP ON A.artist_id = AP.artist_id   -- Join Artist_Performance to get the performances
    JOIN Performance P ON AP.performance_id = P.performance_id -- Join Performance to get the performance details
    JOIN PerformanceType PT ON P.type_id = PT.type_id	       -- Join PerformanceType to filter 'warm up' performances
    JOIN Event E ON P.event_id = E.event_id    		       -- Join Event to get the event and festival
    JOIN Festival F ON E.festival_id = F.festival_id           -- Filter performances for 'warm up' type
    WHERE PT.type_name = 'warm up'
    GROUP BY A.artist_id, A.name, F.festival_id, F.year        -- Group by artist and festival (to count performances in the same festival)
    HAVING COUNT(*) > 2                                        -- Show only the artists that have appeared as warm up more than twice in the same festival
) AS more_than_2_warm_up_artists;
 
-- --------------------------------------------------------------------------------
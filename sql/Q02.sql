-- --------------------------------------------------------------------------------
-- QUERY 2

SELECT 
    A.artist_id, 
    A.name AS artist_name, 
    G.genre_name, 
    IF (
        EXISTS (
            SELECT 1
            FROM Artist_Performance AP
            JOIN Performance P ON AP.performance_id = P.performance_id
            JOIN Event E ON P.event_id = E.event_id
            JOIN Festival F ON E.festival_id = F.festival_id
            WHERE AP.artist_id = A.artist_id
            AND F.year = (2017)     --                            <------------ SPECIFIED YEAR πχ 2017
        ), 
        'YES', 
        'NO'
    ) AS Festival_Participation
FROM Artist A
JOIN Artist_Genre AG ON A.artist_id = AG.artist_id
JOIN Genre G ON AG.genre_id = G.genre_id
WHERE G.genre_name = ('ROCK');  --                           <------------ SPECIFIED MUSIC GENRE πχ ROCK


-- --------------------------------------------------------------------------------

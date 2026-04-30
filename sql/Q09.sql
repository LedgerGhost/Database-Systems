-- --------------------------------------------------------------------------------
-- QUERY 9:

WITH VisitorAttendanceperyear AS (
    SELECT 
        T.visitor_id, 
        V.first_name, 
        V.last_name, 
        E.festival_id,
        F.year        AS festival_year, 
        COUNT(T.ticket_id) AS attendance_count
    FROM Ticket T
    JOIN Visitor V    ON T.visitor_id = V.visitor_id
    JOIN Event E      ON T.event_id   = E.event_id
    JOIN Festival F   ON E.festival_id = F.festival_id
    WHERE T.is_scanned = TRUE
    GROUP BY 
        T.visitor_id, 
        V.first_name, 
        V.last_name, 
        E.festival_id, 
        F.year
    HAVING attendance_count > 3
)

SELECT DISTINCT
    V1.visitor_id AS visitor_1_id, 
    V1.first_name AS visitor_1_first_name, 
    V1.last_name AS visitor_1_last_name,
    V2.visitor_id AS visitor_2_id, 
    V2.first_name AS visitor_2_first_name, 
    V2.last_name AS visitor_2_last_name
FROM VisitorAttendanceperyear AS V1
     JOIN  VisitorAttendanceperyear AS V2 
     ON V1.festival_id = V2.festival_id 
     AND V1.festival_year = V2.festival_year
     AND V1.attendance_count = V2.attendance_count 
     AND V1.visitor_id < V2.visitor_id  -- Ensures unique pairs
ORDER BY visitor_1_id, visitor_2_id;

-- --------------------------------------------------------------------------------
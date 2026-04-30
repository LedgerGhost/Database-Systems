-- --------------------------------------------------------------------------------
-- QUERY 12:

SELECT 
    E.event_date, 
    CEIL(SUM(S.capacity) * 0.05) AS required_security_staff,
    CEIL(SUM(S.capacity) * 0.02) AS required_support_staff,
    CEIL(SUM(S.capacity) * 0.01) AS required_technical_staff
FROM Event E
JOIN Stage S ON E.stage_id = S.stage_id
GROUP BY E.event_date
ORDER BY E.event_date;

-- --------------------------------------------------------------------------------
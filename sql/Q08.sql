-- --------------------------------------------------------------------------------
-- QUERY 8:

SELECT 
    P.personnel_id, 
    P.name 
FROM Personnel P
JOIN PersonnelCategory PC ON P.category_id = PC.category_id
WHERE PC.category_name = 'Support'  -- Only support personnel
  AND P.personnel_id NOT IN (
      SELECT SP.personnel_id 
      FROM Event_Personnel SP
      JOIN Event E ON SP.event_id = E.event_id
      WHERE E.event_date = (CURDATE())    --                            <----------- SPECIFIC DATE e.g. today (CURDATE())
  );


-- --------------------------------------------------------------------------------

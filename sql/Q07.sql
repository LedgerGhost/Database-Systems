-- --------------------------------------------------------------------------------
-- QUERY 7:

WITH FestivalExperience AS (
    SELECT 
        F.festival_id, 
        F.name AS festival_name, 
        F.year AS festival_year, 
        AVG(EL.level_order) AS avg_experience_level
    FROM Festival F
    JOIN Event E ON F.festival_id = E.festival_id
    JOIN Event_Personnel EP ON E.event_id = EP.event_id
    JOIN Personnel P ON EP.personnel_id = P.personnel_id
    JOIN PersonnelCategory PC ON P.category_id = PC.category_id
    JOIN ExperienceLevel EL ON P.experience_level_id = EL.level_id
    WHERE PC.category_name = 'Technical'
    GROUP BY F.festival_id, F.name, F.year
), 
MinExperience AS (
    SELECT 
        MIN(avg_experience_level) AS lowest_avg_experience_level
    FROM FestivalExperience
)
SELECT 
    FE.festival_id, 
    FE.festival_name, 
    FE.festival_year, 
    FE.avg_experience_level AS lowest_avg_experience_level
FROM FestivalExperience FE
JOIN MinExperience ME ON FE.avg_experience_level = ME.lowest_avg_experience_level;

-- --------------------------------------------------------------------------------

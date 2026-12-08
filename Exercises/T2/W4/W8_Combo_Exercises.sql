--------------
-- QUESTION 1  --
-- 5 points --
--------------

-- For ALL project locations, provide total hours worked for each location.
-- Provide a clear view of the status of a project.
--  A project under 50 hours is has status 'Project on time',
--  a project between 50 and 80 hours has status 'Project takes longer than expected',
--  a project with more than 80 hours performed has status 'Project overdue'.
-- NOTE: Table name, order and wording in the sample table.

-- Desired result:

-- location   |Total hours  |Project timing
-- -----------+-------------+----------------
-- Maastricht |  109.9      |Project overdue
-- Eindhoven  |  79.2       |Project takes longer than expected
-- Oegstgeest |  52.4       |Project takes longer than expected
-- Groningen  |  42.7       |Project on time
-- (4 rows)

----------------------
-- ANSWER QUESTION 1 --
----------------------
SELECT p.location, SUM(COALESCE(t.hours, 0)) "Total hours",
       CASE WHEN SUM(COALESCE(t.hours, 0))<50 THEN 'Project on time'
            WHEN SUM(COALESCE(t.hours, 0)) BETWEEN 50 AND 80 THEN 'Project takes longer than expected'
            ELSE 'Project overdue'
       END "Project timing"
FROM projects p
LEFT JOIN tasks t ON(p.project_id=t.project_id)
GROUP BY p.location
ORDER BY "Total hours" DESC;

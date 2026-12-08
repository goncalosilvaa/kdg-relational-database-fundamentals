-- Exercise 1
-- List projects on which at least 3 employees are collaborating. Note the
-- sorting. Solve this exercise in 2 steps.

-- Step 1: Calculate the projects on which at least 3 employees are working
-- so only if hours are completed (table tasks):
    SELECT project_id, count(hours)
    FROM tasks
    GROUP BY project_id
    HAVING COUNT(hours)>=3
    ORDER BY project_id;

-- Step 2: Provide the information of those projects (table projects):
    -- Using Subquery
    SELECT project_id, project_name
    FROM projects
    WHERE project_id IN(
        SELECT project_id
        FROM tasks
        GROUP BY project_id
        HAVING COUNT(hours)>=3
        ORDER BY project_id);

    -- Using JOIN
    SELECT p.project_id, project_name
    FROM projects p
    JOIN tasks t ON(p.project_id=t.project_id)
    GROUP BY p.project_id, project_name
    HAVING COUNT(hours)>=3
    ORDER BY p.project_id;

-- Exercise 2
-- List employees working on projects localised in Eindhoven. Sort
-- descending by employee_id.
    -- Using subquery
    SELECT employee_id, last_name
    FROM employees
    WHERE employee_id IN(
        SELECT employee_id
        FROM tasks
        WHERE project_id IN(
            SELECT project_id
            FROM projects
            WHERE LOWER(location)='eindhoven'))
    ORDER BY employee_id DESC;

    -- Using JOIN
    SELECT DISTINCT e.employee_id, e.last_name
    FROM employees e
    JOIN tasks t ON(e.employee_id=t.employee_id)
    JOIN projects p ON(t.project_id=p.project_id)
    WHERE LOWER(p.location)='eindhoven'
    ORDER BY e.employee_id DESC;

-- Exercise 3
-- List the employees who worked more than 10 hours on the
-- ORDERMANAGEMENT project. Provide the firstname and lastname.
    -- a. Solve using only subqueries.
    SELECT first_name, last_name
    FROM employees
    WHERE employee_id IN(
        SELECT employee_id
        FROM tasks
        WHERE hours>10
        AND project_id=(
            SELECT project_id
            FROM projects
            WHERE UPPER(project_name)='ORDERMANAGEMENT'
            )
        );

    -- b. Solve using subqueries in combination with join.
    SELECT first_name, last_name
    FROM employees e
    JOIN tasks t ON(e.employee_id=t.employee_id)
    WHERE t.hours>10
    AND project_id=(
        SELECT project_id
        FROM projects
        WHERE UPPER(project_name)='ORDERMANAGEMENT'
    );

-- Exercise 4
-- List employees who have at least 2 children.
    -- Using subquery
    SELECT employee_id, last_name
    FROM employees
    WHERE employee_id IN(
        SELECT employee_id
        FROM family_members
        WHERE UPPER(relationship) IN('SON', 'DAUGHTER')
        GROUP BY employee_id
        HAVING COUNT(*)>=2
        )
    ORDER BY employee_id DESC;

    -- Using JOIN
    SELECT e.employee_id, e.last_name
    FROM employees e
    JOIN family_members fm ON(e.employee_id=fm.employee_id)
    WHERE UPPER(fm.relationship) IN('SON', 'DAUGHTER')
    GROUP BY e.employee_id, e.last_name
    HAVING COUNT(*)>=2
    ORDER BY e.employee_id DESC;

-- Exercise 5
-- Which department has the highest wage bill?
    -- Using subquery
    SELECT department_id
    FROM employees
    GROUP BY department_id
    HAVING SUM(salary)=(
            SELECT MAX(sumsal.total)
            FROM (
                SELECT SUM(salary) AS total
                FROM employees
                GROUP BY department_id) AS sumsal
            );

    -- Using FETCH
    SELECT department_id
    FROM employees
    GROUP BY department_id
    ORDER BY SUM(salary) DESC
    FETCH NEXT 1 ROW ONLY;
-- Exercise 1
-- Return all birth dates (sorted) from employees and family members.
-- Result should look like this:
    SELECT TO_CHAR(birth_date, 'YYYY/MM/DD') "birth date"
    FROM employees
    UNION -- ALL
    SELECT TO_CHAR(birth_date, 'YYYY/MM/DD')
    FROM family_members
    ORDER BY 1;

-- Exercise 2
-- Provide all birth dates (not sorted) from the tables employees and family
-- members?
    SELECT TO_CHAR(birth_date, 'YYYY-MM-DD') "birth_date"
    FROM employees
    UNION
    SELECT TO_CHAR(birth_date, 'YYYY-MM-DD')
    FROM family_members;

-- Exercise 3
-- Give all employees who do not have family members.
    SELECT employee_id
    FROM employees
    EXCEPT
    SELECT employee_id
    FROM family_members;

-- Exercise 4
-- Provide all employees who are not department managers:
    SELECT employee_id
    FROM employees
    EXCEPT
    SELECT manager_id
    FROM departments;

-- Exercises on conditional functions and expressions
-- Exercise 1
-- For each child of an employee, display whether his/her age category
-- is child (<18y) or adult (>=18y). Make use of CASE.
    SELECT employee_id, name, relationship,
        CASE
            -- WHEN CAST(TO_CHAR(AGE(birth_date), 'YY') AS INT)<18 THEN 'child'
            WHEN DATE_PART('year', AGE(birth_date))<18 THEN 'child'
        ELSE 'adult'
        END AS age_category
    FROM family_members
    WHERE UPPER(relationship) IN('SON', 'DAUGHTER');

-- Exercise 2
-- Provide the full names of all employees. Make sure there are not too
-- many or too few blanks. To see this clearly, after composing the
-- name, replace each blank with a slash '/'
    SELECT
        CONCAT(CASE WHEN first_name IS NULL OR TRIM(first_name)='' THEN '/' ELSE TRIM(first_name) END,
        CASE WHEN infix IS NULL OR TRIM(infix)='' THEN '/' ELSE CONCAT(' ', TRIM(infix), ' ') END,
        CASE WHEN last_name IS NULL OR TRIM(last_name)='' THEN '/' ELSE TRIM(last_name) END)
    FROM employees;

    SELECT REPLACE(CONCAT_WS(' ', first_name, infix, last_name), ' ', '/')
    FROM employees;

-- Exercise 3:
--
-- a. Show for all employees the first name of their partner.
-- If an employee does not have a partner show the text
-- ‘Single’ instead of his/her first name.
    SELECT e.employee_id, e.first_name, TO_CHAR(e.birth_date, 'YYYY-MM-DD') AS birth_date, COALESCE(fm.name, 'Single') AS partner
    FROM employees e
        LEFT JOIN family_members fm ON(e.employee_id=fm.employee_id)
    WHERE UPPER(fm.relationship)='PARTNER'
        OR fm.employee_id IS NULL;

    SELECT e.employee_id, e.first_name, TO_CHAR(e.birth_date, 'YYYY-MM-DD') AS birth_date, COALESCE(fm.name, 'Single') AS partner
    FROM employees e
        LEFT JOIN family_members fm ON(e.employee_id=fm.employee_id)
        AND UPPER(fm.relationship)='PARTNER';

-- b. Now also show the date of birth of the partner and the
-- first name of the oldest of the two (i.e. the partner with
-- the smallest date of birth).
    SELECT e.employee_id, e.first_name, TO_CHAR(e.birth_date, 'YYYY-MM-DD') AS birth_date, COALESCE(fm.name, 'Single') AS partner,
           TO_CHAR(fm.birth_date, 'YYYY-MM-DD') "birth_date partner",
           CASE
               WHEN fm.employee_id IS NULL THEN e.first_name
               WHEN e.birth_date<=fm.birth_date THEN e.first_name
               ELSE fm.name
           END AS first_name
    FROM employees e
             LEFT JOIN family_members fm ON(e.employee_id=fm.employee_id)
    WHERE UPPER(fm.relationship)='PARTNER'
       OR fm.relationship IS NULL;

    SELECT e.employee_id, e.first_name, TO_CHAR(e.birth_date, 'YYYY-MM-DD') AS birth_date, COALESCE(fm.name, 'Single') AS partner,
           TO_CHAR(fm.birth_date, 'YYYY-MM-DD') "birth_date partner",
           CASE
               WHEN COALESCE(fm.birth_date, CURRENT_DATE)>e.birth_date THEN e.first_name
               ELSE fm.name
               END AS first_name
    FROM employees e
             LEFT JOIN family_members fm ON(e.employee_id=fm.employee_id)
    WHERE UPPER(fm.relationship)='PARTNER'
       OR fm.relationship IS NULL;

    SELECT e.employee_id, e.first_name, TO_CHAR(e.birth_date, 'YYYY-MM-DD') AS birth_date, COALESCE(fm.name, 'Single') AS partner,
           TO_CHAR(fm.birth_date, 'YYYY-MM-DD') "birth_date partner",
           CASE
               WHEN fm.employee_id IS NULL THEN e.first_name
               WHEN e.birth_date<=fm.birth_date THEN e.first_name
               ELSE fm.name
               END AS first_name
    FROM employees e
             LEFT JOIN family_members fm ON(e.employee_id=fm.employee_id)
                AND UPPER(fm.relationship)='PARTNER';

    SELECT e.employee_id, e.first_name, TO_CHAR(e.birth_date, 'YYYY-MM-DD') AS birth_date, COALESCE(fm.name, 'Single') AS partner,
           TO_CHAR(fm.birth_date, 'YYYY-MM-DD') "birth_date partner",
           CASE
               WHEN COALESCE(fm.birth_date, CURRENT_DATE)>e.birth_date THEN e.first_name
               ELSE fm.name
               END AS first_name
    FROM employees e
             LEFT JOIN family_members fm ON(e.employee_id=fm.employee_id)
        AND UPPER(fm.relationship)='PARTNER';

-- Exercise 4
-- Combining different types of functions:
-- a. How many seconds have passed today already?
    SET TIME ZONE 'Europe/Brussels';
    SHOW TIMEZONE;
    SELECT CURRENT_TIMESTAMP;
    SELECT TO_CHAR(CURRENT_TIMESTAMP, 'SSSS');

-- b. Based on the system time, calculate how many minutes
-- before this class ends.
    SELECT -- TO_TIMESTAMP('4/12/2026 12:45', 'DD/MM/YYYY HH24:MI'),
           CURRENT_TIMESTAMP,
           -- TO_TIMESTAMP('4/12/2026 12:45', 'DD/MM/YYYY HH24:MI')-CURRENT_TIMESTAMP,
           CONCAT_WS(' ', 'The class ends in',
                     DATE_PART('hours', TO_TIMESTAMP('4/12/2026 12:45', 'DD/MM/YYYY HH24:MI')-CURRENT_TIMESTAMP)*60+
                     DATE_PART('minutes', TO_TIMESTAMP('4/12/2026 12:45', 'DD/MM/YYYY HH24:MI')-CURRENT_TIMESTAMP), 'minutes.');

-- c. Now calculate the same, but show the result in both hours &
-- minutes?
SELECT -- TO_TIMESTAMP('4/12/2026 12:45', 'DD/MM/YYYY HH24:MI'),
       CURRENT_TIMESTAMP,
       -- TO_TIMESTAMP('4/12/2026 12:45', 'DD/MM/YYYY HH24:MI')-CURRENT_TIMESTAMP,
       CONCAT_WS(' ', 'The class ends in',
                 DATE_PART('hours', TO_TIMESTAMP('4/12/2026 12:45', 'DD/MM/YYYY HH24:MI')-CURRENT_TIMESTAMP), 'hour and',
                 DATE_PART('minutes', TO_TIMESTAMP('4/12/2026 12:45', 'DD/MM/YYYY HH24:MI')-CURRENT_TIMESTAMP), 'minutes.');

-- d. If the class is less than an hour, only display the number of
-- minutes (not the hour) (use a conditional function)
    SELECT -- TO_TIMESTAMP('4/12/2026 12:45', 'DD/MM/YYYY HH24:MI'),
           CURRENT_TIMESTAMP,
           -- TO_TIMESTAMP('4/12/2026 12:45', 'DD/MM/YYYY HH24:MI')-CURRENT_TIMESTAMP,
           CONCAT_WS(' ', 'The class ends in',
                CASE WHEN DATE_PART('hours', TO_TIMESTAMP('4/12/2026 12:45', 'DD/MM/YYYY HH24:MI')-CURRENT_TIMESTAMP)>0 THEN
                     CONCAT_WS(' ', DATE_PART('hours', TO_TIMESTAMP('4/12/2026 12:45', 'DD/MM/YYYY HH24:MI')-CURRENT_TIMESTAMP), 'hour and')
                END,
                     DATE_PART('minutes', TO_TIMESTAMP('4/12/2026 12:45', 'DD/MM/YYYY HH24:MI')-CURRENT_TIMESTAMP), 'minutes.');

-- e. Based on the end time of the class and the system date, print
-- whether the class has ended or is still in progress.
    SELECT CONCAT_WS(' ', 'The class',
            CASE
                WHEN DATE_PART('minutes', TO_TIMESTAMP('4/12/2026 12:45', 'DD-MM-YYYY HH24:MI')-CURRENT_TIMESTAMP)<0 THEN 'has ended.'
                ELSE 'is in progress.'
            END
           );

-- f. Now depending on the end time of the class and the system
-- date, show how long is left (see d. ) or how long it has been
-- finished.
-- Hint: use the ABS(number) function to make any negative
-- number positive (absolute value).
    SELECT CONCAT_WS(' ', 'The class',
                     CASE WHEN DATE_PART('hours', TO_TIMESTAMP('4/12/2026 12:45', 'DD/MM/YYYY HH24:MI')-CURRENT_TIMESTAMP)<=0
                         AND DATE_PART('minutes', TO_TIMESTAMP('4/12/2026 12:45', 'DD/MM/YYYY HH24:MI')-CURRENT_TIMESTAMP)<=0 THEN 'has been over for'
                          ELSE 'is in progress for another'
                     END,
                     CASE WHEN ABS(DATE_PART('hours', TO_TIMESTAMP('4/12/2026 12:45', 'DD/MM/YYYY HH24:MI')-CURRENT_TIMESTAMP))>0 THEN
                         CONCAT_WS(' ', ABS(DATE_PART('hours', TO_TIMESTAMP('4/12/2026 12:45', 'DD/MM/YYYY HH24:MI')-CURRENT_TIMESTAMP)), 'hour(s) and')
                     END,
                     ABS(DATE_PART('minutes', TO_TIMESTAMP('4/12/2026 12:45', 'DD/MM/YYYY HH24:MI')-CURRENT_TIMESTAMP)), 'minutes.');
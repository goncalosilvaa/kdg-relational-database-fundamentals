-- Exercise 1
-- When performing a DML instruction, you may violate constraints.
-- Which constraint(s) are violated in the following instructions?
-- (take the description from the tables EMPLOYEES and DEPARTMENTS)

-- a
INSERT INTO employees
(employee_id,last_name,first_name)
VALUES('999666666','De Ridder','Martine');
-- The "employee_id" provided is already in the employees table.
-- unique constraint violation

-- b
UPDATE employees
SET parking_spot=1
WHERE employee_id='999888888';
-- The "parking_spot" provided is already in the employees table.
-- unique constraint violation

-- c
INSERT INTO employees(employee_id,last_name, salary)
VALUES('999999999','De Ridder', 99000);
-- NOT NULL constraint violation
-- check constraint violation: salary>85000

-- d
DELETE FROM departments
WHERE department_id=3 ;
-- FK constraint violation

-- e
UPDATE employees
SET department_id=15
WHERE department_id=7;
-- non-existing FK violation

-- Exercise 2
-- Write the necessary DML instructions to adapt the database to the new situation below.
-- A new department (department_id =15) 'Human Resources' is established in Antwerp.
    INSERT INTO departments(department_id, department_name)
    VALUES(15, 'Human Resources');

    INSERT INTO locations(department_id, location)
    VALUES(15, 'Antwerp');
-- A new employee is recruited. His name is Jan Janssens; he has employee_id number 999999999 and
-- is assigned to the new department and also becomes head of that department. It is not yet known
-- exactly when Janssens will take up his manager position in the new department.
-- A new project will be set up with project_id 40 and name 'Training'. The project will be carried out in
-- Antwerp and will be supported by the new department.
    INSERT INTO employees(employee_id, first_name, last_name, gender, department_id)
    VALUES('999999999', 'Jan', 'Janssens', 'M', 15);

    UPDATE departments
    SET manager_id='999999999'
    WHERE department_id=15;

    INSERT INTO projects(project_id, project_name, location, department_id)
    VALUES(40, 'Training', 'Antwerp', 15);
-- In the department, 2 employees will be employed for the time being, namely Joosten (sofi_nr
-- 999333333) and Bock (sofi_nr 999111111).
-- Joosten will get Janssens as his direct boss, Bock will get
-- Joosten as his direct boss.
    INSERT INTO employees(employee_id, first_name, last_name, gender)
    VALUES('999333333', 'Joosten', '', 'M');

    UPDATE employees
    SET manager_id='999999999'
    WHERE employee_id='999333333';

    INSERT INTO employees(employee_id, first_name, last_name, gender)
    VALUES('999111111', 'Bock', '','M');

    UPDATE employees
    SET manager_id='999333333'
    WHERE employee_id='999111111';

    UPDATE employees
    SET department_id=15
    WHERE employee_id IN('999333333', '999111111');
-- Joosten already performed 20 h on the new project, Bock 10 h.
    INSERT INTO tasks
    VALUES('999333333', 40, 20),
          ('999111111', 40, 10);

-- Exercise 3
-- In the departments table, the attribute department_name must be widened to 25 character
-- positions
    ALTER TABLE departments
        ALTER COLUMN department_name SET DATA TYPE VARCHAR(25);
        -- ALTER COLUMN department_name TYPE VARCHAR(25); shorter way

-- Exercise 4
-- In the projects table, enforce that the project name is entered in uppercase.
-- If the data is not correct, adjust it AFTER adding the constraint.
-- Make sure that the constraint is validated.
    ALTER TABLE projects
        ADD CONSTRAINT ch_projects_project_name
            CHECK(project_name=UPPER(project_name))
            NOT VALID;

-- FIX IT
    UPDATE projects
    SET project_name=UPPER(project_name)
    WHERE project_name<>UPPER(project_name);

-- VALIDATE
    ALTER TABLE projects
    VALIDATE CONSTRAINT ch_projects_project_name;

-- Exercise 5
-- In the employees table, the attribute email must be added (20 characters).
-- The attribute is mandatory. Make sure the field is filled with the string 'unknown' for the existing
-- rows.
-- Bonus points if you can solve this in 1 statement!
    ALTER TABLE employees
        ADD COLUMN email VARCHAR(20)
        DEFAULT 'unknown';

    ALTER TABLE employees
    ALTER COLUMN email SET NOT NULL;

    -- OR

    ALTER TABLE employees
    DROP COLUMN IF EXISTS email,
    ADD COLUMN email VARCHAR(20)
        DEFAULT 'unknown'
        NOT NULL;

-- Exercise 6
-- In the departments table, the NOT NULL constraint on the department name must be removed
    ALTER TABLE departments
    ALTER COLUMN department_name DROP NOT NULL;

-- Exercise 7
-- In the employees table, the attribute email must be removed again.
    ALTER TABLE employees
    DROP COLUMN IF EXISTS email;

-- Exercise 8
-- In the projects table, remove the check constraint on project name.
-- TIP: If you don't know the name, you can also look up the check constraint.
-- select * from pg_constraint where contype = 'c';
-- --(c = check, f = foreign, u = unique)
    ALTER TABLE projects
    DROP CONSTRAINT IF EXISTS ch_projects_project_name;

    ALTER TABLE projects
    DROP CONSTRAINT IF EXISTS
    (SELECT conname
     FROM pg_constraint
     WHERE contype = 'c');

    SELECT conname
    FROM pg_constraint
    WHERE contype = 'c'
    AND conname LIKE '%projects%';

-- Exercise 9
-- In the table family_members, for the attribute gender one must also allow the values f and m (i.e.
-- additionally with lowercase letters).
    ALTER TABLE family_members
        DROP CONSTRAINT IF EXISTS ch_family_members_gender,
        ADD CONSTRAINT ch_family_members_gender CHECK(UPPER(gender) IN(LOWER('F'), LOWER('M')));

-- Exercise 10
-- On the table departments, place a foreign key to the table employees; (if it would not already exist)
    ALTER TABLE departments
        ADD CONSTRAINT fk_departments_manager_id
        FOREIGN KEY (manager_id)
        REFERENCES employees(employee_id);

-- Exercise 11
-- Remove the tables you created above. Don't use CASCADE so remember the order!
    DROP TABLE IF EXISTS family_members;
    DROP TABLE IF EXISTS locations;
    DROP TABLE IF EXISTS tasks;
    DROP TABLE IF EXISTS projects;
    ALTER TABLE employees
        DROP CONSTRAINT IF EXISTS fk_employees_department_id;
    DROP TABLE IF EXISTS departments;
    DROP TABLE IF EXISTS employees;

-- Exercise 12
-- Which query can be used to retrieve the highest department number of departments.
-- (use FETCH...)
    SELECT department_id
    FROM departments
    ORDER BY department_id DESC
    FETCH FIRST 1 ROW ONLY;

-- Exercise 13
-- Change the department_id column from the table departments to an identity column that continues
-- with the next available department_id number.
-- 13a) Make sure the data type of the column is INTEGER, do not drop or change the foreign keys.
-- 13b) Make department_id an identity column.
    ALTER TABLE employees
        ALTER COLUMN department_id SET DATA TYPE INTEGER;
    ALTER TABLE projects
        ALTER COLUMN department_id SET DATA TYPE INTEGER;
    ALTER TABLE locations
        ALTER COLUMN department_id SET DATA TYPE INTEGER;
    ALTER TABLE departments
        ALTER COLUMN department_id SET DATA TYPE INTEGER;

    ALTER TABLE departments
        ALTER COLUMN department_id ADD GENERATED ALWAYS AS IDENTITY (START WITH 8);

-- Exercise 14
-- Add the new department ICT to the departments table.
-- Verify that the identity column has assigned the expected department_id.
    INSERT INTO departments(department_name) VALUES('ICT');

    SELECT departments.department_id, department_name
    FROM departments
    ORDER BY department_id;

-- Exercise 15
-- Change the identity column from the table departments so that we can insert the following
-- department manually.
-- Department_id: 100
-- Department_name: ‘HR’
    ALTER TABLE departments
        ALTER COLUMN department_id SET GENERATED BY DEFAULT;

    INSERT INTO departments(department_id, department_name) VALUES(100, 'HR');

    SELECT department_id, department_name
    FROM departments
    ORDER BY department_id;

-- Exercise 16
-- Remove the identity column from the table departments.
--
-- Try to insert a new department ‘Research’ without passing an department_id.
-- Explain the error.
    ALTER TABLE departments
        ALTER COLUMN department_id DROP IDENTITY IF EXISTS;


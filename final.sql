DROP DATABASE IF EXISTS OfficeDB;
CREATE DATABASE OfficeDB;
USE OfficeDB;

CREATE TABLE Employees (
	employee_id INT PRIMARY KEY,
	full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone_number VARCHAR(20) UNIQUE,
    hire_date DATE,
    salary DECIMAL(14,2) CHECK (salary > 0)
);

DELIMITER //
CREATE TRIGGER hire_date_add 
BEFORE INSERT ON Employees
FOR EACH ROW 
BEGIN 
	IF (NEW.hire_date IS NULL) THEN
		UPDATE Employees
        SET NEW.hire_date = CURDATE() ;
    END IF;
END
// DELIMITER ;

CREATE TABLE Employee_Details (
	detail_id INT PRIMARY KEY,
    employee_id INT UNIQUE,
    citizen_id VARCHAR(20) UNIQUE NOT NULL,
    address VARCHAR(100) NOT NULL,
    working_status ENUM ('Active', 'Inactive'),
    FOREIGN KEY (employee_id) REFERENCES Employees(employee_id) 
);

CREATE TABLE Departments (
	department_id INT PRIMARY KEY,
    department_name VARCHAR(100) UNIQUE NOT NULL,
    description TEXT
);

CREATE TABLE Projects (
	project_id INT PRIMARY KEY,
    project_name VARCHAR(100) NOT NULL,
    department_id INT,
	FOREIGN KEY (department_id) REFERENCES Departments(department_id),
    budget DECIMAL(14,2) CHECK ( budget > 0 ),
    project_status ENUM('Pending', 'Doing', 'Done')
);

CREATE TABLE Work_Assignments (
	assignment_id INT PRIMARY KEY,
    employee_id INT,
	project_id INT,
    start_date DATE NOT NULL,
    deadline DATE NOT NULL,
    completed_date DATE,
    FOREIGN KEY (employee_id) REFERENCES Employees(employee_id),
    FOREIGN KEY (project_id) REFERENCES Projects(project_id)
);

INSERT INTO Employees VALUES
(1, 'Nguyen Van A', 'anv@gmail.com', '0901234567', '2022-01-15', 12000000),
(2, 'Tran Thi B', 'btt@gmail.com', '0912345678', '2021-05-20', 18000000),
(3, 'Le Van C', 'cle@yahoo.com', '0922334455', '2023-02-10', 9500000),
(4, 'Pham Minh D', 'dpham@hotmail.com', 0933445566, '2020-11-05', 22000000),
(5, 'Hoang Anh E', 'ehoang@gmail.com', '0944556677', '2023-01-12', 15000000);

INSERT INTO Employee_Details VALUES
(1, 1, '123456789', 'Ha Noi', 'Active'),
(2, 2, '234567890', 'Hai Phong', 'Active'),
(3, 3, '345678901', 'Da Nang', 'Inactive'),
(4, 4, '456789012', 'Ho Chi Minh', 'Active'),
(5, 5, '567890123', 'Can Tho', 'Active');

INSERT INTO Departments VALUES
(1, 'IT', 'Phòng công nghệ thông tin'),
(2, 'HR', 'Phòng nhân sự'),
(3, 'Marketing', 'Phòng marketing'),
(4, 'Finance', 'Phòng tài chính'),
(5, 'Sales', 'Phòng kinh doanh');

INSERT INTO Projects VALUES
(1, 'Website Company', 1, 50000000, 'Doing'),
(2, 'Recruitment 2025', 2, 20000000, 'Pending'),
(3, 'Ads Campaign', 3, 30000000, 'Doing'),
(4, 'Accounting System', 4, 45000000, 'Done'),
(5, 'Customer Expansion', 5, 25000000, 'Pending');

INSERT INTO Work_Assignments VALUES
(101, 1, 1, '2024-01-10', '2024-02-10', NULL),
(102, 2, 2, '2024-02-01', '2024-03-01', '2024-02-25'),
(103, 3, 3, '2024-03-05', '2024-04-05', NULL),
(104, 4, 4, '2023-10-10', '2023-12-10', '2023-12-05'),
(105, 5, 5, '2024-04-01', '2024-05-01', NULL);

-- UPDATE & DELETE
UPDATE Projects
SET budget = budget + 5000000
WHERE department_id = 1;

DELETE FROM Work_Assignments 
WHERE completed_date IS NOT NULL AND YEAR(start_date) > 2024;

-- TRUY VẤN CƠ BẢN 
-- Câu 1
SELECT project_id, project_name, budget 
FROM Projects
WHERE department_id = 1 AND budget > 30000000;
-- Câu 2
SELECT employee_id, full_name, email 
FROM Employees
WHERE email LIKE '%@gmail.com';
-- Câu 3
SELECT employee_id, full_name, salary
FROM Employees
ORDER BY salary DESC
LIMIT 3 OFFSET 1;

-- TRUY VẤN NÂNG CAO
-- Câu 1
SELECT assignment_id, full_name, project_name, start_date, deadline
FROM Work_Assignments a
JOIN Employees e
	ON a.employee_id = e.employee_id
JOIN Projects p
	ON a.project_id = p.project_id
WHERE a.completed_date IS NULL;
-- Câu 2
SELECT department_name, SUM(budget) AS total_budget 
FROM Projects p
JOIN Departments d 
	ON p.department_id = d.department_id
GROUP BY department_name
HAVING total_budget > 40000000;
-- Câu 3
SELECT e.employee_id, full_name, working_status 
FROM Employees e
JOIN Employee_Details ed
	ON e.employee_id = ed.employee_id
WHERE working_status = 'Active' AND e.employee_id NOT IN 
	(SELECT DISTINCT employee_id
     FROM Work_Assignments w
     JOIN Projects p
		ON w.project_id = p.project_id
     WHERE budget > 40000000);

-- INDEX & VIEW
-- Câu 1
CREATE INDEX idx_assignment_dates ON Work_Assignments(start_date ,completed_date);
-- Câu 2
CREATE VIEW vw_overdue_assignments AS
SELECT assignment_id, full_name, project_name, start_date, deadline
FROM Work_Assignments a
JOIN Employees e
	ON a.employee_id = e.employee_id
JOIN Projects p
	ON a.project_id = p.project_id
WHERE completed_date IS NULL OR completed_date > CURDATE();

SELECT * FROM vw_overdue_assignments;

-- TRIGGER 
-- Câu 1
DELIMITER //
CREATE TRIGGER trg_after_assignment_insert 
AFTER INSERT ON Work_Assignments
FOR EACH ROW 
BEGIN
	UPDATE Projects
    SET project_status = 'Doing'
    WHERE project_id = NEW.project_id;
END
// DELIMITER ;
-- Câu 2
DELIMITER //
CREATE TRIGGER trg_prevent_delete_employee
BEFORE DELETE ON Employees
FOR EACH ROW
BEGIN
	DECLARE p_complete_check INT;
    
    SELECT employee_id INTO p_complete_check
    FROM Work_Assignments;
    
	IF p_complete_check IN (SELECT DISTINCT employee_id FROM Work_Assignments WHERE completed_date IS NULL) THEN 
		SIGNAL SQLSTATE '45000';
	END IF;
END
// DELIMITER ;

DELETE FROM Employees
WHERE employee_id = 1;
-- STORED PROCEDURE
-- Câu 1
DELIMITER //
CREATE PROCEDURE sp_check_project_budget 
	(IN p_project_id INT, OUT p_message VARCHAR(100)) 
BEGIN
	DECLARE p_budget DECIMAL(14,2);
    
    SELECT budget INTO p_budget
    FROM Projects
    WHERE project_id = p_project_id;
    
	IF p_budget > 40000000 THEN
		SET p_message = 'Ngân sách cao';
	ELSEIF p_budget BETWEEN 20000000 AND 40000000 THEN
		SET p_message = 'Ngân sách trung bình';
    ELSEIF p_budget < 20000000 THEN 
		SET p_message = 'Ngân sách thấp';
	END IF;
END
// DELIMITER ;

CALL sp_check_project_budget(1,@msg);
SELECT @msg AS MSG;
-- Câu 2
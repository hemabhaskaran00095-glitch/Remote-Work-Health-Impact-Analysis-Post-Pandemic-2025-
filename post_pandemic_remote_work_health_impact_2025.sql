CREATE DATABASE Impact_2025;
DROP DATABASE Impact_2025;
USE Impact_2025;
CREATE TABLE Social_Isolation (
    Social_Isolation_Score INT PRIMARY KEY,
    Category VARCHAR (200)
);
SELECT*FROM Social_Isolation;
DROP TABLE Remote_Work_Health;
CREATE TABLE Remote_Work_Health (
    Survey_Date DATE,
    Age INT,
    Gender VARCHAR(20),
    Region VARCHAR(50),
    Industry VARCHAR(100) NOT NULL,
    Job_Role VARCHAR(100) NOT NULL,
    Work_Arrangement VARCHAR(20),
    Hours_Per_Week INT,
    Mental_Health_Status VARCHAR(100),
    Burnout_Level VARCHAR(20),
    Work_Life_Balance_Score INT,
    Physical_Health_Issues VARCHAR(255),
    Social_Isolation_Score INT,
    Salary_Range VARCHAR(50),
    FOREIGN KEY (Social_Isolation_Score)
REFERENCES Social_Isolation (Social_Isolation_Score)
);
-- Data Exploration --
SELECT count(Survey_Date) FROM remote_work_health;
-- Sample data --
SELECT * FROM remote_work_health LIMIT 10;
-- Null values --
Select * FROM remote_work_health WHERE
Survey_Date IS NULL OR 
Age IS NULL OR 
Gender IS NULL OR 
Region IS NULL OR 
Industry IS NULL OR 
Job_Role IS NULL OR 
Work_Arrangement IS NULL OR 
Hours_Per_Week IS NULL OR 
Mental_Health_Status IS NULL OR 
Burnout_Level IS NULL OR 
Work_Life_Balance_Score IS NULL OR 
Physical_Health_Issues IS NULL OR 
Social_Isolation_Score IS NULL OR
Salary_Range IS NULL
;
-- Requirement queries of for data analysis and business key problem  --
ALTER TABLE Remote_Work_Health
ADD COLUMN Row_Count INT AUTO_INCREMENT PRIMARY KEY FIRST;
SELECT * FROM Remote_Work_Health;
/*Q1. Write the SQL Query to Find How Many Female Workers Have More Than Two Health Issues
based on Work Arrangement*/
DROP VIEW  Physical_Health_Gender;
CREATE VIEW  Physical_Health_Gender AS
SELECT   Gender, Work_Arrangement, Physical_Health_Issues,
CASE
	WHEN TRIM(Physical_Health_Issues) = "None" THEN 0
    ELSE LENGTH(Physical_Health_Issues)-LENGTH(REPLACE(Physical_Health_Issues, ';', '')) + 1
END AS Health_Issues_Count FROM Remote_Work_Health;
SELECT Work_Arrangement, count(Health_Issues_Count) FROM Physical_Health_Gender
WHERE Gender="Female" AND Health_Issues_Count>2 GROUP BY Work_Arrangement;
/*Q2. Write the SQL Query to Count the number of people with high burnout by Job_Role on a weekly basis*/
DROP TABLE Burnout_Level_Week;
CREATE TABLE Burnout_Level_Week  AS
SELECT Row_Count, Job_Role, Burnout_Level, Survey_Date, 
CEIL(DAYOFMONTH(Survey_Date) / 7) AS WeekOfMonth FROM remote_work_health;
SELECT count(Row_Count) AS Data_Analyst_HighBurnout_2 FROM Burnout_Level_Week 
WHERE WeekOfMonth=2 AND Burnout_Level="High" AND Job_Role="Data Analyst";
/*Q3. Write the SQL Query for Industry wise What was the last Average salary they received,
Display the Particular One Industrial (Professional Services) Average Salary*/
ALTER TABLE Remote_Work_Health
ADD COLUMN Starting_Salary VARCHAR (20),
ADD COLUMN Ending_Salary VARCHAR (20);
UPDATE Remote_Work_Health SET
Starting_Salary=SUBSTRING_INDEX(Salary_Range, '-', 1),
Ending_Salary=SUBSTRING_INDEX(Salary_Range, '-', -1);
UPDATE Remote_Work_Health SET 
Starting_Salary=REPLACE(REPLACE(REPLACE(Starting_Salary, "$", ''),"K", ''), '+', '')*1000,
Ending_Salary = REPLACE(REPLACE(REPLACE(Ending_Salary, '$', ''),"K", ''),'+', '')*1000;
SELECT Industry, Ending_Salary, AVG (Ending_Salary)
OVER (PARTITION BY Industry) AS AvgSalary_Industry FROM Remote_Work_Health
WHERE Industry="Professional Services"  LIMIT 1;
/*Q5. Write the SQL Query for More Than 20 Female Work in Which in Industry, Job_Role*/
WITH Gender_IJ AS 
(
SELECT Industry, Job_Role, count(Gender) AS Count_Gender,
count(CASE WHEN Gender="Male" THEN 0 END) AS Count_MGender,
count(CASE WHEN Gender="Female" THEN 1 END) AS Count_FGender
FROM Remote_Work_Health GROUP BY Industry,Job_Role HAVING Count_FGender>20)
SELECT*FROM Gender_IJ;
/*Q6. Write the SQL Query for How Many People Have Very High Isolation,
Work_Life_Balance is Balance, Mental_Health_Status is ADHD*/
SELECT r.Row_Count, r.Industry, r.Job_Role, r.Work_Arrangement, r.Work_Life_Balance_Score, s.Category 
FROM  Remote_Work_Health AS r JOIN Social_Isolation AS s
ON r.Social_Isolation_Score=s.Social_Isolation_Score
WHERE Category="Very High Isolation" AND Work_Life_Balance_Score=5 AND Mental_Health_Status="ADHD";
/*Q7. Write the SQL Query for how many Region and start with As*/
SELECT*FROM Remote_Work_Health WHERE Region LIKE "As%";
SELECT*FROM Remote_Work_Health WHERE Region LIKE "O_eania";
SELECT DISTINCT Region FROM Remote_Work_Health;
/*Q8. Write the SQL Query for Top 3 Job Roles with average lowest Burnout*/
DROP TABLE Burnout_Job_Role;
CREATE TABLE Burnout_Job_Role AS 
SELECT Job_Role, Burnout_Level,
CASE
	WHEN TRIM(Burnout_Level) = "Low" THEN 1
    WHEN TRIM(Burnout_Level) = "Medium" THEN 2
	ELSE 3
END AS Burnout_Level_Score FROM Remote_Work_Health; 
SELECT Job_Role,  AVG(Burnout_Level_Score) FROM Burnout_Job_Role GROUP BY Job_Role
ORDER BY AVG(Burnout_Level_Score) ASC
LIMIT 3; 
/*Q9. Write the SQL Query for Burnout level in Medium and High*/
SELECT*FROM Remote_Work_Health WHERE Burnout_Level IN ("Medium","High");
/*Q10. Write the SQL Query for nth Ending Salary and How to Call It*/
DROP PROCEDURE SelectAllCustomers;
DELIMITER $$
CREATE PROCEDURE nth_value_Ending_Salary() 
BEGIN
  SELECT *, nth_value(Ending_Salary, 3) OVER (PARTITION BY Job_Role ORDER BY Ending_Salary DESC ROWS 
BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS nth FROM Remote_Work_Health;
END $$
DELIMITER ;
CALL nth_value_Ending_Salary();
 




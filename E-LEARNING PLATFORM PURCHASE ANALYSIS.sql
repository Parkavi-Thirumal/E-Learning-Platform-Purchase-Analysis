Create Database E_learner_DB;
Use E_learner_DB;
-- // Learners info table//
Create table Learners_info
(
Learner_id int primary key, full_name Varchar(50),Country varchar(20)
);
-- //Courses_info Table//
Create table Courses_info
(
Course_id int, Course_name varchar(50),Category Varchar(20),Unit_price Decimal(10,2),
Primary key (Course_id)
);
-- //Purchases Table
Create table Purchases
(
Purchase_id int,Learner_id int,Course_id int,Quantity int, Purchase_date Date default(current_date),
Primary key (Purchase_id),
foreign key (learner_id) references Learners_info(Learner_id),
Foreign key (Course_id) references Courses_info (Course_id)
);
SHOW CREATE TABLE Purchases;
-- //Inserting values Learners_infor//
Insert into Learners_info(Learner_id,Full_name,Country)
Values(101,'John Smith','USA'),
(102,'Priya Kumar','India'),
(103,'David Lee','Canada'),
(104,'Sophia Brown','UK'),
(105,'Ahmed Ali','UAE'),
(106,'Praveen kumar','India');
Select* from Learners_info;
-- // Inserting values into Courses_info//
Insert into Courses_info (Course_id,Course_name,Category,Unit_price)
Values(1001,'SQL Mastery','Beginner',3000),
(1002,'Python for Data Science','Intermediate',5000),
(1003,'Power BI Dashboarding','Advanced',7000),
(1004,'Machine Learning','Advanced',9000),
(1005,'Excel Analytics','Beginner',2500);
Select* from Courses_info;
-- // inserting values for Purchase table//
insert into purchases (Purchase_id, Learner_id,Course_id,Quantity,Purchase_date)
Values (1,101,1001,2,'2026-01-10'),
(2,101,1002,1,'2026-02-15'),
(3,102,1003,2,'2026-03-01'),
(4,103,1001,1,'2026-01-20'),
(5,103,1004,1,'2026-04-12'),
(6,104,1002,3,'2026-02-08'),
(7,105,1005,2,'2026-05-05'),
(8,102,1004,1,'2026-06-01');
insert into purchases (Purchase_id, Learner_id,Course_id,Quantity)
Values (9,101,1004,2);

Select* from purchases;
Truncate table purchases;
-- //  Display: Learner name, Course name, Category, Quantity, Total amount, Purchase date//
Select l.Full_name As learner_name,
c.Course_name as Course,
c.Category as Category,
p.Quantity as Quantity,
format(p.quantity*c.unit_price,2) as Total_amount,
p.purchase_date as Purchase_date from purchases p
Inner join learners_info l on p.learner_id=l.learner_id
inner join courses_info c on p.Course_id=C.Course_id
Order by (p.quantity*c.unit_price) desc;
-- // LEFT join//
SELECT l.full_name,c.course_name,p.quantity
FROM learners_info l
LEFT JOIN purchases p
ON l.learner_id = p.learner_id
LEFT JOIN courses_info c
ON p.course_id = c.course_id;
-- // Right join
SELECT l.full_name, c.course_name, p.quantity
FROM learners_info l
RIGHT JOIN purchases p
ON l.learner_id = p.learner_id
RIGHT JOIN courses_info c
ON p.course_id = c.course_id;

-- //Display each learner’s total spending with their country//
Select l.learner_id as ID, l.full_name as name,l.Country as country,
Sum(p.Quantity*c.unit_price) as Total_spendings 
from Learners_info l
Join Purchases p on l.learner_id=p.Learner_id
JOIN courses_info c ON p.course_id = c.course_id
GROUP BY l.learner_id,l.full_name,l.country;
-- //Find the top 3 most purchased courses by quantity//
SELECT c.course_name,
SUM(p.quantity) AS Total_Quantity
FROM courses_info c
JOIN purchases p
ON c.course_id = p.course_id
GROUP BY c.course_id,c.course_name
ORDER BY Total_Quantity DESC
LIMIT 3;
-- //Category Revenue and Unique Learners//
SELECT c.category,
SUM(p.quantity * c.unit_price) AS Total_Revenue,
COUNT(DISTINCT p.learner_id) AS Unique_Learners
FROM courses_info c
JOIN purchases p
ON c.course_id = p.course_id
GROUP BY c.category;
-- //List learners who purchased from more than one category//
SELECT l.full_name,
COUNT(DISTINCT c.category) AS Category_Count
FROM learners_info l
JOIN purchases p
ON l.learner_id = p.learner_id
JOIN courses_info c
ON p.course_id = c.course_id
GROUP BY l.learner_id,l.full_name
HAVING COUNT(DISTINCT c.category) > 1;
-- //Courses Never Purchased//
SELECT c.course_name
FROM courses_info c
LEFT JOIN purchases p
ON c.course_id = p.course_id
WHERE p.purchase_id IS NULL;
-- //Find learners whose total spending is above the average learner spending//
SELECT l.full_name,
SUM(p.quantity * c.unit_price) AS Total_Spending
FROM learners_info l
JOIN purchases p
ON l.learner_id = p.learner_id
JOIN courses_info c
ON p.course_id = c.course_id
GROUP BY l.learner_id,l.full_name
HAVING SUM(p.quantity * c.unit_price) >
(
    SELECT AVG(total_spend)
    FROM
    (SELECT SUM(p.quantity*c.unit_price) AS total_spend
        FROM purchases p
        JOIN courses_info c
        ON p.course_id=c.course_id
        GROUP BY p.learner_id
    ) avg_table
);
-- //Display courses whose price is higher than any course in the ‘Beginner’ category//
SELECT course_name,unit_price
FROM courses_info
WHERE unit_price >
(
    SELECT MAX(unit_price)
    FROM courses_info
    WHERE category='Beginner'
);
-- //Find learners who spent more than the average spending in their country//
SELECT
l.full_name,
l.country,
SUM(p.quantity * c.unit_price) AS Total_Spending
FROM learners_info l
JOIN purchases p
ON l.learner_id = p.learner_id
JOIN courses_info c
ON p.course_id = c.course_id
GROUP BY l.learner_id,l.full_name,l.country
HAVING Total_Spending >
(
SELECT AVG(country_spending)
FROM
(
SELECT
l2.country,
sUM(p2.quantity*c2.unit_price) country_spending
FROM learners_info l2
JOIN purchases p2
ON l2.learner_id=p2.learner_id
JOIN courses_info c2
ON p2.course_id=c2.course_id
WHERE l2.country=l.country
GROUP BY l2.learner_id
) x
);
INSERT INTO learners_info(Learner_id,full_name,country)
VALUES
(107,'Rahul Sharma','India'),
(108,'Anita Rao','India');
-- //Display learners with spending above 10,000//
WITH learner_spending AS
(
SELECT
l.full_name,
SUM(p.quantity*c.unit_price) AS Total_Spending
FROM learners_info l
JOIN purchases p
ON l.learner_id=p.learner_id
JOIN courses_info c
ON p.course_id=c.course_id
GROUP BY l.learner_id,l.full_name
)
SELECT *
FROM learner_spending
WHERE Total_Spending > 10000;
-- //Classify learners based on spending//
SELECT
l.full_name,
SUM(p.quantity*c.unit_price) AS Total_Spending,
CASE
WHEN SUM(p.quantity*c.unit_price) > 15000
THEN 'High Value'
WHEN SUM(p.quantity*c.unit_price) BETWEEN 8000 AND 15000
THEN 'Medium Value'
ELSE 'Low Value'
END AS Customer_Category
FROM learners_info l
JOIN purchases p
ON l.learner_id=p.learner_id
JOIN courses_info c
ON p.course_id=c.course_id
GROUP BY l.learner_id,l.full_name;
-- //Null handling//
SELECT
c.course_name,
COALESCE(COUNT(p.purchase_id),0) AS Purchase_Count
FROM courses_info c
LEFT JOIN purchases p
ON c.course_id=p.course_id
GROUP BY c.course_id,c.course_name;
-- // View//
CREATE VIEW category_performance_view AS
SELECT
c.category,
SUM(p.quantity*c.unit_price) AS Total_Revenue,
COUNT(p.purchase_id) AS Number_Of_Purchases,
AVG(p.quantity*c.unit_price) AS Avg_Revenue_Per_Purchase
FROM courses_info c
JOIN purchases p
ON c.course_id=p.course_id
GROUP BY c.category;
SELECT * FROM category_performance_view;
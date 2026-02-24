

-- Q: Creating a table called Customers. It has columns for customer ID, first name, last name, and email. Data types: INT for numbers and VARCHAR for text.

CREATE TABLE Customers (
   customer_id INT PRIMARY KEY,
   first_name VARCHAR(50),
   last_name VARCHAR(50),
   email VARCHAR(100) UNIQUE
);

-- Products table(product_id,product_name, category,price,stock_quantity)
CREATE TABLE Products(
	product_id INT PRIMARY KEY,
	product_name VARCHAR(50),
	category VARCHAR(50),
	price FLOAT,
	stock_quantity INT
);

-- Order table(order_id,customer_id(foreign key),product_id(foreign key),quantity,order_date)

CREATE TABLE Orders(
order_id INT PRIMARY KEY,
customer_id INT NOT NULL,
product_id INT NOT NULL,
quantity INT NOT NULL,
order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
CONSTRAINT fk_customer
  FOREIGN KEY(customer_id)
      REFERENCES Customers(customer_id),
CONSTRAINT fk_product
  FOREIGN KEY(product_id)
      REFERENCES Products(product_id)
);

-- Q: You need to add a phone number column in the Customers table.

ALTER TABLE Customers
ADD Phone VARCHAR(15);

-- DML Command (INSERT, UPDATE, SELECT, DELETE)

-- Q: Let's add a new row in our existing Customers table −
INSERT INTO Customers(customer_id, first_name, last_name, email, phone)
	VALUES (1, 'Alice', 'Johnson', 'alice.johnson@example.com', '123-456-7890');

-- Q: Add multiple rows in Customers, Products, Orders tables
INSERT INTO Customers VALUES 
	(2, 'Bob', 'Smith', 'bob.smith@example.com', '234-567-8901'),
     (3, 'Carol', 'Taylor', 'carol.taylor@example.com', '345-678-9012'),
(4, 'Deb', 'Mallick', 'deb.mallick@example.com', '456-789-0123');

INSERT INTO Products VALUES 
	(101, 'Laptop', 'Electronics', 1000.00, 10),
	(102, 'Smartphone', 'Electronics', 800.00, 20),
	(103, 'Office Chair', 'Furniture', 150.00, 5);

INSERT INTO Orders VALUES
	(1,1,101,1),
	(2,2,103,2),
	(3,3,102,1);
INSERT INTO Orders VALUES
	(4,1,101,1);
	
	

-- Q: To know what is inside the Customers table, fetches the first name, last name and email of all customers.

-- SELECT * FROM Customers;
-- SELECT * FROM Products;
-- SELECT * FROM Orders;

SELECT first_name, last_name, email
FROM Customers;

-- Q: If Alice changes her phone number,
UPDATE Customers SET phone = '987-654-3210' WHERE customer_id = 1;

-- Q: Let us say Alice asks to remove her data entirely,
DELETE FROM Customers WHERE customer_id = 1;


SELECT * FROM Customers WHERE last_name = 'Smith'; -- Q: Find Customers with last name = 'smith'
SELECT product_name, price FROM Products WHERE price < 900 ORDER BY price; -- Q: Fetch products below certain price which sort by price

-- Q: Count the product in each category
SELECT category, COUNT(*) AS total_products 
	From Products 
	GROUP BY category; 

-- Q: Total Revenue generated per category
SELECT SUM(o.quantity * p.price) AS Total_revenue 
	FROM Orders o 
	JOIN Products p ON o.product_id = p.product_id
	GROUP BY p.category;



-- Q: Fetch the customers orders
SELECT c.first_name, c.last_name, p.product_name, o.quantity
	FROM Orders o
	JOIN Customers c ON o.customer_id = c.customer_id
	JOIN Products p ON o.product_id = p.product_id;

-- Q: Customers with or without orders
SELECT c.first_name, c.last_name , o.order_date , o.quantity
	FROM Customers c
	LEFT JOIN Orders o ON c.customer_id = o.customer_id;

--Q: Fetch the customers which ordered most expensive products in each category
-- Subqueries in WHERE clause
SELECT first_name, last_name, phone  
FROM Customers WHERE customer_id 
	IN( SELECT customer_id FROM Orders 
		WHERE product_id = (
			SELECT product_id FROM Products 
			WHERE price = (SELECT MAX(price) FROM Products)
		)
	);

-- Using Join 
SELECT first_name, last_name, phone  
FROM Customers c 
	JOIN Orders o ON o.customer_id = c.customer_id 
	JOIN Products p ON p.product_id = o.product_id 
	WHERE p.price = (SELECT MAX(price) FROM Products);


-- Q: Total Quantity ordered by each product
-- Subqueries in SELECT clause
SELECT p.product_id , p.product_name , 
	(SELECT SUM(o.quantity) From Orders o
	WHERE o.product_id = p.product_id) As total_quantity
From Products p;

--  using join
SELECT p.product_id , p.product_name , SUM(o.quantity) As Total_Quantity FROM Products p
JOIN Orders o ON o.product_id = p.product_id
GROUP BY p.product_id 
ORDER BY p.product_id;


-- Q: Total revenue per product
--  Subqueries in FROM clause
SELECT product_name , revenue 
FROM (
	SELECT p.product_name , SUM(o.quantity * p.price) As revenue FROM Orders o
	JOIN Products p ON o.product_id = p.product_id
	GROUP BY p.product_name
) As revenue_table;


-- Q: Create view for customer Orders
CREATE VIEW CustomerOrders AS
SELECT c.first_name, c.last_name, p.product_name , o.quantity , o.order_date
FROM Orders o
JOIN Customers c ON o.customer_id = c.customer_id
JOIN Products p ON o.product_id = p.product_id;

SELECT * FROM CustomerOrders;


--  create trigger function
create or replace function updateStock()
returns trigger
as $BODY$
begin
   update Products
   set stock_quantity = stock_quantity - new.quantity
   where product_id = new.product_id;
return new;
end;
$BODY$
language 'plpgsql';

-- create trigger
CREATE  OR REPLACE TRIGGER updateStock_trig
AFTER INSERT ON Orders
FOR EACH ROW
EXECUTE PROCEDURE updateStock();

SELECT p.product_id,p.stock_quantity,o.order_id,o.quantity FROM Products p
	JOIN Orders o ON p.product_id = o.product_id
	GROUP BY p.product_id;      --TODO :ERROR:  column "o.order_id" must appear in the GROUP BY clause or be used in an aggregate function

DELETE FROM Orders WHERE order_id = 4;
INSERT INTO Orders (order_id, customer_id, product_id, quantity, order_date)
VALUES (4, 1, 102, 3, '2023-11-05 10:00:00');

-- DROP PROCEDURE getproductsbycategory(character varying) ;
-- -- Create a stored procedure named "GetProductsBycategory"
CREATE OR REPLACE PROCEDURE GetProductsByCategory(in_Category VARCHAR(50))
AS $$
BEGIN
   SELECT product_name, product_id FROM Products  WHERE category = in_Category;
END;
$$ LANGUAGE 'plpgsql';

--  Fetch table using procedure with INTO identifier
CREATE OR REPLACE PROCEDURE get_productpercategory(
	IN category_in character varying,
	OUT product_name_out character varying,
	OUT product_id_out integer)
LANGUAGE 'plpgsql'
AS $BODY$
BEGIN
    SELECT product_name, product_id
    INTO product_name_out, product_id_out
    FROM Products
    WHERE category = category_in;
END;
	$BODY$;

-- Use value from procedure out parameters
CREATE OR REPLACE PROCEDURE printproductpercategory(
	)
LANGUAGE 'plpgsql'
AS $BODY$
DECLARE 
	p_name VARCHAR;
	p_id INT;
BEGIN
	CALL get_productPerCategory('Furniture', p_name, p_id);
	RAISE NOTICE 'Product_id: % ,Product_name: %',p_id,p_name;
END;
$BODY$;

CALL get_productPerCategory('Furniture', NULL, 0); -- Dsplay dataoutput
CALL printproductpercategory(); -- print msg


-- For given product check stockQuantity and if it is than add order and update stock
CREATE OR REPLACE PROCEDURE pr_buy_products(p_product_name VARCHAR,p_quantity INT,p_customer_id INT)
LANGUAGE 'plpgsql'
AS $$
DECLARE 
	v_cnt int;
	v_pid int;
BEGIN
	 SELECT count(1) , product_id
	 INTO v_cnt , v_pid
	 FROM Products
	 WHERE product_name = p_product_name AND stock_quantity >= p_quantity
	 GROUP BY product_id;		-- TODO:Why I have to used this ????

	 if v_cnt > 0 then
	 	INSERT INTO Orders(order_id,customer_id,product_id,quantity,order_date)
	 		VALUES(5,p_customer_id,v_pid,p_quantity,current_date);
		RAISE NOTICE 'UpdateStock';
	 else
	 	RAISE NOTICE 'Out of stock';
	 end if;
END;
$$;

CALL pr_buy_products('Laptop',2,3);


-- Print 1 to 10 number with recursive queries

WITH RECURSIVE recu_tbl AS
(
	SELECT 1 AS n
	UNION
	SELECT (n + 1)
	FROM recu_tbl WHERE n < 10
)
SELECT * FROM recu_tbl;


-- Materialized table

CREATE TABLE random_tbl (id int, val decimal);

INSERT INTO random_tbl
SELECT 1, random() FROM generate_series(1,10000000);

INSERT INTO random_tbl
SELECT 2, random() FROM generate_series(1,10000000);

-- It takes 3 sec
SELECT id , avg(val) , count(1)
FROM random_tbl
GROUP BY id;

--  Compile time 3 sec at once and stored data at creation time 
CREATE MATERIALIZED VIEW random_tbl_view AS
SELECT id , avg(val) , count(1)
FROM random_tbl
GROUP BY id;

-- Fetch in few milis
SELECT * FROM random_tbl_view;

-- Doing some change in random_tbl
DELETE FROM random_tbl WHERE id = 2;

-- Get changed value of stored data table do refresh
REFRESH MATERIALIZED VIEW random_tbl_view;

/* TODO ERROR: Why get ERROR for product_id must mention in group or aggregate fun
SELECT count(1) , product_id
FROM Products
WHERE product_name = 'Laptop' AND stock_quantity >= 1;
*/
/*TODO
Diff of Function and stored proceure 
GeeksForgeek(https://www.geeksforgeeks.org/computer-science-fundamentals/difference-between-function-and-procedure/)
ChatGPT(https://chatgpt.com/c/697c38f2-d2e0-8322-8925-cd0fa3de2de2)
*/



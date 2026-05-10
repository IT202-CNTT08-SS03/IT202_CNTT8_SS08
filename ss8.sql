CREATE DATABASE SalesManager;
USE SalesManager;
CREATE TABLE Category (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL UNIQUE
);
CREATE TABLE Customer (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    gender TINYINT CHECK (gender IN (0, 1)), -- 0: Nữ, 1: Nam
    birthday DATE
);
CREATE TABLE Product (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(150) NOT NULL,
    price DECIMAL(15, 2) CHECK (price > 0),
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES Category(category_id)
);
CREATE TABLE Orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(50),
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);
CREATE TABLE Order_Detail (
    order_id INT,
    product_id INT,
    quantity INT CHECK (quantity > 0),
    price_at_sale DECIMAL(15, 2),
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);
INSERT INTO Category (category_name) VALUES ('Laptop'), ('Smartphone'), ('Phụ kiện');

INSERT INTO Customer (full_name, email, gender, birthday) VALUES 
('Nguyễn Văn A', 'ana@gmail.com', 1, '2005-05-20'),
('Trần Thị B', 'bti@gmail.com', 0, '1998-12-10'),
('Lê Văn C', 'cle@gmail.com', 1, '2010-02-15'),
('Phạm Thị D', 'dpham@gmail.com', 0, '1992-07-30'),
('Hoàng Văn E', 'ehoang@gmail.com', 1, '2001-03-25');

INSERT INTO Product (product_name, price, category_id) VALUES 
('Macbook Pro', 45000000, 1),
('iPhone 15', 22000000, 2),
('Chuột Logitech', 500000, 3),
('Dell XPS', 35000000, 1),
('Bàn phím cơ', 1200000, 3);

INSERT INTO Orders (customer_id, status) VALUES (1, 'Completed'), (2, 'Pending'), (1, 'Completed'), (4, 'Cancelled');

INSERT INTO Order_Detail VALUES (1, 1, 1, 45000000), (1, 3, 2, 500000), (2, 2, 1, 22000000), (3, 4, 1, 35000000);
UPDATE Product SET price = 46000000 WHERE product_id = 1;

UPDATE Customer SET email = 'new_email@gmail.com' WHERE customer_id = 2;

DELETE FROM Orders WHERE status = 'Cancelled';
SELECT 
    full_name AS 'Họ tên', 
    email AS 'Email', 
    CASE 
        WHEN gender = 1 THEN 'Nam' 
        ELSE 'Nữ' 
    END AS 'Giới tính'
FROM Customer;
SELECT full_name, birthday, (YEAR(NOW()) - YEAR(birthday)) AS age
FROM Customer
ORDER BY birthday DESC
LIMIT 3;
SELECT o.order_id, o.order_date, c.full_name
FROM Orders o
INNER JOIN Customer c ON o.customer_id = c.customer_id;
SELECT cat.category_name, COUNT(p.product_id) AS total_products
FROM Category cat
JOIN Product p ON cat.category_id = p.category_id
GROUP BY cat.category_name
HAVING total_products >= 2;
SELECT product_name, price
FROM Product
WHERE price > (SELECT AVG(price) FROM Product);
SELECT * 
FROM Customer
WHERE customer_id NOT IN (SELECT DISTINCT customer_id FROM Orders);
SELECT cat.category_name, SUM(od.quantity * od.price_at_sale) AS category_revenue
FROM Category cat
JOIN Product p ON cat.category_id = p.category_id
JOIN Order_Detail od ON p.product_id = od.product_id
GROUP BY cat.category_name
HAVING category_revenue > (
    SELECT AVG(rev_table.total_rev) * 1.2
    FROM (
        SELECT SUM(quantity * price_at_sale) AS total_rev
        FROM Order_Detail od2
        JOIN Product p2 ON od2.product_id = p2.product_id
        GROUP BY p2.category_id
    ) AS rev_table
);



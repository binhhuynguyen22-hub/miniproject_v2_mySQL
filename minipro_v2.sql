CREATE DATABASE sales_management;
USE sales_management;

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    gender TINYINT,
    birth_date DATE,
    is_vip BOOLEAN DEFAULT FALSE
);

CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(50),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_details (
    order_detail_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT NOT NULL,
    price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO customers (full_name, email, gender, birth_date, is_vip) VALUES
('Nguyen Van A', 'a@gmail.com', 1, '2000-05-10', TRUE),
('Tran Thi B', 'b@gmail.com', 0, '1998-07-21', FALSE),
('Le Van C', 'c@gmail.com', 1, '2003-01-15', TRUE),
('Pham Thi D', 'd@gmail.com', 0, '1995-09-09', FALSE),
('Hoang Van E', 'e@gmail.com', 1, '2001-12-01', TRUE);

INSERT INTO categories (category_name) VALUES
('Điện tử'),
('Thời trang'),
('Gia dụng'),
('Sách'),
('Thể thao');

INSERT INTO products (product_name, price, category_id) VALUES
('Laptop', 20000000, 1),
('Điện thoại', 15000000, 1),
('Áo thun', 300000, 2),
('Nồi cơm', 2000000, 3),
('Giày thể thao', 1200000, 5);

INSERT INTO orders (customer_id, status) VALUES
(1, 'COMPLETED'),
(2, 'COMPLETED'),
(3, 'CANCELLED'),
(1, 'COMPLETED'),
(5, 'COMPLETED');

INSERT INTO order_details (order_id, product_id, quantity, price) VALUES
(1, 1, 1, 20000000),
(1, 3, 2, 300000),
(2, 2, 1, 15000000),
(4, 5, 1, 1200000),
(5, 4, 1, 2000000);

UPDATE products
SET price = 18000000
WHERE product_id = 1;

UPDATE customers
SET email = 'newemail@gmail.com'
WHERE customer_id = 2;

DELETE FROM order_details
WHERE order_detail_id = 3;

SELECT 
    full_name,
    email,
    CASE 
        WHEN gender = 1 THEN 'Nam'
        ELSE 'Nữ'
    END AS gender_text
FROM customers;

SELECT *,
       YEAR(NOW()) - YEAR(birth_date) AS age
FROM customers
ORDER BY age ASC
LIMIT 3;

SELECT o.order_id, c.full_name, o.order_date
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id;

SELECT c.category_name, COUNT(p.product_id) AS total_products
FROM categories c
JOIN products p ON c.category_id = p.category_id
GROUP BY c.category_name
HAVING COUNT(p.product_id) >= 2;

SELECT *
FROM products
WHERE price > (SELECT AVG(price) FROM products);

SELECT *
FROM customers
WHERE customer_id NOT IN (
    SELECT customer_id FROM orders
);

SELECT c.category_name, SUM(od.quantity * od.price) AS revenue
FROM categories c
JOIN products p ON c.category_id = p.category_id
JOIN order_details od ON p.product_id = od.product_id
GROUP BY c.category_name
HAVING revenue > (
    SELECT AVG(total_rev) * 1.2
    FROM (
        SELECT SUM(od.quantity * od.price) AS total_rev
        FROM order_details od
        GROUP BY od.order_id
    ) t
);

SELECT *
FROM products p
WHERE price = (
    SELECT MAX(price)
    FROM products
    WHERE category_id = p.category_id
);

SELECT full_name
FROM customers
WHERE is_vip = TRUE
AND customer_id IN (
    SELECT customer_id
    FROM orders
    WHERE order_id IN (
        SELECT order_id
        FROM order_details
        WHERE product_id IN (
            SELECT product_id
            FROM products
            WHERE category_id = (
                SELECT category_id
                FROM categories
                WHERE category_name = 'Điện tử'
            )
        )
    )
);

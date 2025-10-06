USE technosol_db;

CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50),
    email VARCHAR(50),
    phone VARCHAR(25),
    address VARCHAR(100),
    registration_date DATE DEFAULT (CURRENT_DATE)
);

INSERT INTO customers (name, email, phone, address, registration_date)
VALUES ('Zahra', 'zahra@gmail.com', '077 301 59 14', 'Baku, Azerbaijan', '2025-06-18'), 
       ('Fatima', 'fatima@gmail.com', '077 301 59 13', 'Ganja, Azerbaijan', '2025-06-17'), 
       ('Mahdi', 'mahdi@gmail.com', '077 301 59 12', 'Shaki, Azerbaijan', '2025-06-16'), 
       ('Milad', 'milad@gmail.com', '077 301 59 11', 'Lankaran, Azerbaijan', '2025-06-15');

select * from customers;

drop table customers;
truncate table customers;


CREATE TABLE employees (
    employee_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50),
    position VARCHAR(50),
    hire_date DATE DEFAULT (CURRENT_DATE),
    salary DECIMAL(10, 2)
);

INSERT INTO employees (name, position, salary)  
VALUES ('Ali', 'Menecer', 1500.00), 
       ('Vali', 'Satici', 900.00), 
       ('Leyla', 'administrator', 1200.00), 
       ('Aysel', 'IT support', 1300.00),
       ('Nicat', 'Satici', 1300.00);

select * from employees;

drop table employees;
truncate table employees;


CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50),
    category VARCHAR(50),
    price DECIMAL(10, 2),
    stock_quantity INT DEFAULT 0
);

INSERT INTO products (name, category, price, stock_quantity) 
VALUES ('Lenovo Laptop', 'laptop', 950.00, 12),
       ('HP Printer', 'printer', 200.00, 25),
       ('Logitech Mouse', 'mouse', 25.50, 50),
	   ('Dell Monitor', 'monitor', 180.75, 20),
       ('Asus Keyboard', 'keyboard', 40.00, 30);
       
select * from products;


CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    employee_id INT,
    order_date DATE DEFAULT (CURRENT_DATE),
    total_amount DECIMAL(10, 2),
    
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id)
);

INSERT INTO orders (customer_id, employee_id, total_amount) VALUES
(1, 2, 1200.00),  -- Zahra müştəri, Vəli satıcı
(2, 2, 250.00),   -- Fatima müştəri, Vəli satıcı
(3, 5, 950.00),   -- Mahdi müştəri, Nicat satıcı
(4, 5, 180.75),   -- Milad müştəri, Nicat satıcı
(1, 2, 350.25);   -- Zahra yenə sifariş verib, yenə Vəli satıb

select * from orders;

drop table orders;


CREATE TABLE order_items (
    item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT,
    unit_price DECIMAL(10, 2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 2, 500.00),   -- order 1, product 1 (laptop), 2 ədəd, 500 AZN
(1, 3, 1, 200.00),   -- order 1, product 3 (printer), 1 ədəd, 200 AZN
(2, 2, 3, 300.00),   -- order 2, product 2 (məsələn monitor), 3 ədəd, 300 AZN
(3, 1, 1, 500.00),   -- order 3, product 1 (laptop), 1 ədəd, 500 AZN
(4, 4, 5, 150.00);   -- order 4, product 4 (məsələn klaviatura), 5 ədəd, 150 AZN

select * from order_items;


CREATE TABLE payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    payment_date DATE DEFAULT (CURRENT_DATE),
    payment_method VARCHAR(20),
    amount DECIMAL(10, 2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);


INSERT INTO payments (order_id, payment_method, amount) VALUES
(1, 'card', 1200.00),
(2, 'cash', 250.00),
(3, 'transfer', 950.00),
(4, 'card', 180.75),
(5, 'cash', 350.25);

select * from payments
where order_id != 1;



-- 1. Son 1 ayda hansı məhsuldan neçə ədəd satılıb?
SELECT 
    p.name AS product_name,
    SUM(oi.quantity) AS total_sold
FROM 
    order_items oi
JOIN 
    orders o ON oi.order_id = o.order_id
JOIN 
    products p ON oi.product_id = p.product_id
WHERE 
    o.order_date >= CURDATE() - INTERVAL 1 MONTH   -- CURDATE() → '2025-06-20';   INTERVAL 1 MONTH → '2025-05-20'
GROUP BY 
    p.name
ORDER BY 
    total_sold DESC;


-- 2. Ən çox gəlir gətirən işçi kimdir?
SELECT 
    e.name,
    SUM(o.total_amount) AS total_amount
FROM 
    employees e
JOIN 
    orders o ON e.employee_id = o.employee_id
GROUP BY 
    e.name
ORDER BY 
    total_amount DESC;  -- LIMIT 1
    

-- 3. Hansı müştəri ən çox sifariş verib?
SELECT 
    c.name, 
    COUNT(o.order_id) AS total_orders
FROM 
    customers c
JOIN 
    orders o ON c.customer_id = o.customer_id
GROUP BY
    c.name
ORDER BY 
    total_orders DESC
LIMIT 1;


-- 4. Stoku 30-dan az olan məhsullar hansılardır?
SELECT 
    name,
    category,
    stock_quantity
FROM 
    products
WHERE 
    stock_quantity < 30;


-- 5. 2025-06-01 ilə 2025-06-20 arası ümumi satış məbləği nə qədərdir?
SELECT 
    SUM(total_amount) AS total_sales
FROM 
    orders
WHERE 
    order_date BETWEEN '2025-06-01' AND '2025-06-20';


-- 6. Hər bir məhsulun satışı üzrə ümumi gəliri tapın.
SELECT 
    p.name,
    SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM 
    order_items oi
JOIN 
    products p ON oi.product_id = p.product_id
GROUP BY 
    p.name
ORDER BY 
    total_revenue DESC;
CREATE DATABASE IF NOT EXISTS online_sales_db;
USE online_sales_db;

-- Xóa bảng nếu đã tồn tại
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(10) NOT NULL UNIQUE
);

CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(255) NOT NULL UNIQUE
);

CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(255) NOT NULL UNIQUE,
    price DECIMAL(10,2) NOT NULL CHECK (price > 0),
    category_id INT NOT NULL,
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    status ENUM('Pending','Completed','Cancel') DEFAULT 'Pending',
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT NOT NULL CHECK (quantity > 0),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

--  PHẦN A – TRUY VẤN DỮ LIỆU CƠ BẢN --
-- Danh sách tất cả danh mục sản phẩm
SELECT * FROM categories;

-- Đơn hàng có trạng thái COMPLETED
SELECT * 
FROM orders
WHERE status = 'Completed';

-- Danh sách sản phẩm sắp xếp theo giá giảm dần
SELECT * 
FROM products
ORDER BY price DESC;

-- 5 sản phẩm giá cao nhất, bỏ qua 2 sản phẩm đầu
SELECT * 
FROM products
ORDER BY price DESC
LIMIT 5 OFFSET 2;

-- PHẦN B – TRUY VẤN NÂNG CAO --
-- Sản phẩm kèm tên danh mục
SELECT 
    p.product_id,
    p.product_name,
    p.price,
    c.category_name
FROM products p
JOIN categories c ON p.category_id = c.category_id;

-- Danh sách đơn hàng (order_id, order_date, customer_name, status)
SELECT 
    o.order_id,
    o.order_date,
    c.customer_name,
    o.status
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id;

-- Tổng số lượng sản phẩm trong từng đơn hàng
SELECT 
    o.order_id,
    SUM(oi.quantity) AS total_quantity
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_id;

-- Thống kê số đơn hàng của mỗi khách hàng
SELECT 
    c.customer_name,
    COUNT(o.order_id) AS total_orders
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name;

-- Khách hàng có tổng số đơn hàng >= 2
SELECT 
    c.customer_name,
    COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(o.order_id) >= 2;

-- Giá trung bình, thấp nhất, cao nhất theo danh mục
SELECT 
    c.category_name,
    AVG(p.price) AS avg_price,
    MIN(p.price) AS min_price,
    MAX(p.price) AS max_price
FROM products p
JOIN categories c ON p.category_id = c.category_id
GROUP BY c.category_id, c.category_name;

-- PHẦN C – TRUY VẤN LỒNG (SUBQUERY) --
-- Sản phẩm có giá cao hơn giá trung bình
SELECT *
FROM products
WHERE price > (
    SELECT AVG(price)
    FROM products
);

-- Khách hàng đã từng đặt ít nhất 1 đơn hàng
SELECT *
FROM customers
WHERE customer_id IN (
    SELECT DISTINCT customer_id
    FROM orders
);

-- Đơn hàng có tổng số lượng sản phẩm lớn nhất
SELECT order_id
FROM order_items
GROUP BY order_id
HAVING SUM(quantity) = (
    SELECT MAX(total_qty)
    FROM (
        SELECT SUM(quantity) AS total_qty
        FROM order_items
        GROUP BY order_id
    ) t
);

-- Tên khách hàng mua sản phẩm thuộc danh mục có giá trung bình cao nhất
SELECT DISTINCT c.customer_name
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE p.category_id = (
    SELECT category_id
    FROM products
    GROUP BY category_id
    ORDER BY AVG(price) DESC
    LIMIT 1
);

-- Từ bảng tạm, thống kê tổng số lượng sản phẩm đã mua của từng khách hàng
SELECT 
    t.customer_id,
    SUM(t.quantity) AS total_quantity
FROM (
    SELECT 
        o.customer_id,
        oi.quantity
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
) t
GROUP BY t.customer_id;

-- Sản phẩm có giá cao nhất (subquery trả về 1 giá trị)
SELECT *
FROM products
WHERE price = (
    SELECT MAX(price)
    FROM products
);
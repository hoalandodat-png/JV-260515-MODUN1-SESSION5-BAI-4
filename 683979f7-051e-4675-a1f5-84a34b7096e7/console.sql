-- 1. Tạo cơ sở dữ liệu và Schema
--CREATE DATABASE session02;

-- LƯU Ý QUAN TRỌNG:
-- Sau khi chạy lệnh tạo DATABASE, bạn cần kết nối vào database session02
-- (Ví dụ dùng lệnh: \c session02) rồi mới chạy tiếp các lệnh dưới đây.

--CREATE SCHEMA bt4;

-- ==========================================
-- 2. DDL - Tạo cấu trúc các bảng trong schema bt4
-- ==========================================

-- Tạo bảng khách hàng
CREATE TABLE bt4.customers (
                               customer_id SERIAL PRIMARY KEY,
                               customer_name VARCHAR(100),
                               city VARCHAR(50)
);

-- Tạo bảng đơn hàng
CREATE TABLE bt4.orders (
                            order_id SERIAL PRIMARY KEY,
                            customer_id INT REFERENCES bt4.customers(customer_id),
                            order_date DATE,
                            total_amount NUMERIC(10,2)
);

-- Tạo bảng chi tiết đơn hàng
CREATE TABLE bt4.order_items (
                                 item_id SERIAL PRIMARY KEY,
                                 order_id INT REFERENCES bt4.orders(order_id),
                                 product_name VARCHAR(100),
                                 quantity INT,
                                 price NUMERIC(10,2)
);
/*
 ALIAS:
Hiển thị danh sách tất cả các đơn hàng với các cột:
Tên khách (customer_name)
Ngày đặt hàng (order_date)
Tổng tiền (total_amount)
 */
SELECT
    c.customer_name AS "Tên khách",
    o.order_date AS "Ngày đặt hàng",
    o.total_amount AS "Tổng tiền"
FROM
    bt4.customers c
        INNER JOIN
    bt4.orders o ON c.customer_id = o.customer_id;
/*
 Aggregate Functions:
Tính các thông tin tổng hợp:
Tổng doanh thu (SUM(total_amount))
Trung bình giá trị đơn hàng (AVG(total_amount))
Đơn hàng lớn nhất (MAX(total_amount))
Đơn hàng nhỏ nhất (MIN(total_amount))
Số lượng đơn hàng (COUNT(order_id))
 */
SELECT
    SUM(total_amount) AS "Tổng doanh thu",
    AVG(total_amount) AS "Trung bình giá trị đơn hàng",
    MAX(total_amount) AS "Đơn hàng lớn nhất",
    MIN(total_amount) AS "Đơn hàng nhỏ nhất",
    COUNT(order_id) AS "Số lượng đơn hàng"
FROM
    bt4.orders;
/*
GROUP BY / HAVING:
Tính tổng doanh thu theo từng thành phố
chỉ hiển thị những thành phố có tổng doanh thu lớn hơn 10.000
 */
SELECT
    c.city AS "Thành phố",
    SUM(o.total_amount) AS "Tổng doanh thu"
FROM
    bt4.customers c
        INNER JOIN
    bt4.orders o ON c.customer_id = o.customer_id
GROUP BY
    c.city
HAVING
    SUM(o.total_amount) > 10000;
/*
 JOIN:
Liệt kê tất cả các sản phẩm đã bán, kèm:
Tên khách hàng
Ngày đặt hàng
Số lượng và giá
(JOIN 3 bảng customers, orders, order_items)
 */
SELECT
    oi.product_name AS "Tên sản phẩm",
    c.customer_name AS "Tên khách hàng",
    o.order_date AS "Ngày đặt hàng",
    oi.quantity AS "Số lượng",
    oi.price AS "Giá"
FROM
    bt4.customers c
        INNER JOIN
    bt4.orders o ON c.customer_id = o.customer_id
        INNER JOIN
    bt4.order_items oi ON o.order_id = oi.order_id;
/*
 Subquery:
Tìm tên khách hàng có tổng doanh thu cao nhất.
Gợi ý: Dùng SUM(total_amount) trong subquery để tìm MAX
 */
SELECT
    c.customer_name AS "Tên khách hàng",
    SUM(o.total_amount) AS "Tổng doanh thu"
FROM
    bt4.customers c
        INNER JOIN
    bt4.orders o ON c.customer_id = o.customer_id
GROUP BY
    c.customer_id,
    c.customer_name
HAVING
    SUM(o.total_amount) = (
        -- BƯỚC 2: Tìm giá trị lớn nhất (MAX) từ các tổng tiền
        SELECT MAX(customer_total)
        FROM (
                 -- BƯỚC 1: Tính tổng tiền của từng khách hàng
                 SELECT SUM(total_amount) AS customer_total
                 FROM bt4.orders
                 GROUP BY customer_id
             ) AS sum_table
    );
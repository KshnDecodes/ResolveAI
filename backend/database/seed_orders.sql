-- Multi-Agent Customer Support System: MVP seed data
-- PostgreSQL. Run in the chosen project database (e.g. support_ai).
-- All records are synthetic; amounts are in INR.
-- Dates are relative to the first successful seed date.
-- Re-running this script preserves existing rows (does not reset the demo).

BEGIN;

CREATE TABLE IF NOT EXISTS orders (
    order_id VARCHAR(12) PRIMARY KEY,
    customer_id VARCHAR(12) NOT NULL,
    customer_name VARCHAR(100) NOT NULL,
    product_name VARCHAR(100) NOT NULL,
    amount NUMERIC(10, 2) NOT NULL CHECK (amount > 0),
    order_status VARCHAR(20) NOT NULL CHECK (order_status IN (
        'PROCESSING', 'SHIPPED', 'OUT_FOR_DELIVERY', 'DELIVERED', 'CANCELLED'
    )),
    order_date DATE NOT NULL,
    delivery_date DATE,
    CHECK (
        (order_status = 'DELIVERED' AND delivery_date IS NOT NULL
         AND delivery_date >= order_date)
        OR (order_status <> 'DELIVERED' AND delivery_date IS NULL)
    )
);

-- Five orders per customer: recent delivery, old delivery, and other statuses.
INSERT INTO orders (
    order_id, customer_id, customer_name, product_name,
    amount, order_status, order_date, delivery_date
) VALUES
    ('ORD1001', 'C001', 'Rahul Sharma', 'Wireless Headphones', 2499.00, 'DELIVERED', CURRENT_DATE - 3, CURRENT_DATE - 0),
    ('ORD1002', 'C001', 'Rahul Sharma', 'USB-C Charger', 1299.00, 'DELIVERED', CURRENT_DATE - 12, CURRENT_DATE - 8),
    ('ORD1003', 'C001', 'Rahul Sharma', 'Power Bank', 1799.00, 'SHIPPED', CURRENT_DATE - 3, NULL),
    ('ORD1004', 'C001', 'Rahul Sharma', 'Earbuds', 1999.00, 'PROCESSING', CURRENT_DATE - 1, NULL),
    ('ORD1005', 'C001', 'Rahul Sharma', 'Smartphone', 14999.00, 'CANCELLED', CURRENT_DATE - 2, NULL),
    ('ORD1006', 'C002', 'Priya Patel', 'Wireless Mouse', 899.00, 'DELIVERED', CURRENT_DATE - 5, CURRENT_DATE - 1),
    ('ORD1007', 'C002', 'Priya Patel', 'Smartwatch', 3999.00, 'DELIVERED', CURRENT_DATE - 14, CURRENT_DATE - 9),
    ('ORD1008', 'C002', 'Priya Patel', 'Monitor', 11999.00, 'SHIPPED', CURRENT_DATE - 4, NULL),
    ('ORD1009', 'C002', 'Priya Patel', 'Wireless Headphones', 2499.00, 'PROCESSING', CURRENT_DATE - 2, NULL),
    ('ORD1010', 'C002', 'Priya Patel', 'USB-C Charger', 1299.00, 'OUT_FOR_DELIVERY', CURRENT_DATE - 3, NULL),
    ('ORD1011', 'C003', 'Amit Verma', 'Laptop', 45999.00, 'DELIVERED', CURRENT_DATE - 7, CURRENT_DATE - 2),
    ('ORD1012', 'C003', 'Amit Verma', 'USB-C Hub', 1499.00, 'DELIVERED', CURRENT_DATE - 16, CURRENT_DATE - 10),
    ('ORD1013', 'C003', 'Amit Verma', 'External SSD', 5999.00, 'SHIPPED', CURRENT_DATE - 5, NULL),
    ('ORD1014', 'C003', 'Amit Verma', 'Wireless Mouse', 899.00, 'PROCESSING', CURRENT_DATE - 1, NULL),
    ('ORD1015', 'C003', 'Amit Verma', 'Smartwatch', 3999.00, 'CANCELLED', CURRENT_DATE - 4, NULL),
    ('ORD1016', 'C004', 'Neha Shah', 'Webcam', 2299.00, 'DELIVERED', CURRENT_DATE - 9, CURRENT_DATE - 3),
    ('ORD1017', 'C004', 'Neha Shah', 'Tablet', 18999.00, 'DELIVERED', CURRENT_DATE - 15, CURRENT_DATE - 11),
    ('ORD1018', 'C004', 'Neha Shah', 'Mechanical Keyboard', 3499.00, 'SHIPPED', CURRENT_DATE - 3, NULL),
    ('ORD1019', 'C004', 'Neha Shah', 'Laptop', 45999.00, 'PROCESSING', CURRENT_DATE - 2, NULL),
    ('ORD1020', 'C004', 'Neha Shah', 'USB-C Hub', 1499.00, 'OUT_FOR_DELIVERY', CURRENT_DATE - 5, NULL),
    ('ORD1021', 'C005', 'Rohan Mehta', 'Earbuds', 1999.00, 'DELIVERED', CURRENT_DATE - 7, CURRENT_DATE - 4),
    ('ORD1022', 'C005', 'Rohan Mehta', 'Smartphone', 14999.00, 'DELIVERED', CURRENT_DATE - 17, CURRENT_DATE - 12),
    ('ORD1023', 'C005', 'Rohan Mehta', 'Bluetooth Speaker', 1999.00, 'SHIPPED', CURRENT_DATE - 4, NULL),
    ('ORD1024', 'C005', 'Rohan Mehta', 'Webcam', 2299.00, 'PROCESSING', CURRENT_DATE - 1, NULL),
    ('ORD1025', 'C005', 'Rohan Mehta', 'Tablet', 18999.00, 'CANCELLED', CURRENT_DATE - 2, NULL),
    ('ORD1026', 'C006', 'Sneha Joshi', 'Wireless Headphones', 2499.00, 'DELIVERED', CURRENT_DATE - 9, CURRENT_DATE - 5),
    ('ORD1027', 'C006', 'Sneha Joshi', 'USB-C Charger', 1299.00, 'DELIVERED', CURRENT_DATE - 19, CURRENT_DATE - 13),
    ('ORD1028', 'C006', 'Sneha Joshi', 'Power Bank', 1799.00, 'SHIPPED', CURRENT_DATE - 5, NULL),
    ('ORD1029', 'C006', 'Sneha Joshi', 'Earbuds', 1999.00, 'PROCESSING', CURRENT_DATE - 2, NULL),
    ('ORD1030', 'C006', 'Sneha Joshi', 'Smartphone', 14999.00, 'OUT_FOR_DELIVERY', CURRENT_DATE - 3, NULL),
    ('ORD1031', 'C007', 'Arjun Singh', 'Wireless Mouse', 899.00, 'DELIVERED', CURRENT_DATE - 11, CURRENT_DATE - 6),
    ('ORD1032', 'C007', 'Arjun Singh', 'Smartwatch', 3999.00, 'DELIVERED', CURRENT_DATE - 18, CURRENT_DATE - 14),
    ('ORD1033', 'C007', 'Arjun Singh', 'Monitor', 11999.00, 'SHIPPED', CURRENT_DATE - 3, NULL),
    ('ORD1034', 'C007', 'Arjun Singh', 'Wireless Headphones', 2499.00, 'PROCESSING', CURRENT_DATE - 1, NULL),
    ('ORD1035', 'C007', 'Arjun Singh', 'USB-C Charger', 1299.00, 'CANCELLED', CURRENT_DATE - 4, NULL),
    ('ORD1036', 'C008', 'Anjali Desai', 'Laptop', 45999.00, 'DELIVERED', CURRENT_DATE - 13, CURRENT_DATE - 7),
    ('ORD1037', 'C008', 'Anjali Desai', 'USB-C Hub', 1499.00, 'DELIVERED', CURRENT_DATE - 20, CURRENT_DATE - 15),
    ('ORD1038', 'C008', 'Anjali Desai', 'External SSD', 5999.00, 'SHIPPED', CURRENT_DATE - 4, NULL),
    ('ORD1039', 'C008', 'Anjali Desai', 'Wireless Mouse', 899.00, 'PROCESSING', CURRENT_DATE - 2, NULL),
    ('ORD1040', 'C008', 'Anjali Desai', 'Smartwatch', 3999.00, 'OUT_FOR_DELIVERY', CURRENT_DATE - 5, NULL),
    ('ORD1041', 'C009', 'Vikram Rao', 'Webcam', 2299.00, 'DELIVERED', CURRENT_DATE - 3, CURRENT_DATE - 0),
    ('ORD1042', 'C009', 'Vikram Rao', 'Tablet', 18999.00, 'DELIVERED', CURRENT_DATE - 22, CURRENT_DATE - 16),
    ('ORD1043', 'C009', 'Vikram Rao', 'Mechanical Keyboard', 3499.00, 'SHIPPED', CURRENT_DATE - 5, NULL),
    ('ORD1044', 'C009', 'Vikram Rao', 'Laptop', 45999.00, 'PROCESSING', CURRENT_DATE - 1, NULL),
    ('ORD1045', 'C009', 'Vikram Rao', 'USB-C Hub', 1499.00, 'CANCELLED', CURRENT_DATE - 2, NULL),
    ('ORD1046', 'C010', 'Pooja Gupta', 'Earbuds', 1999.00, 'DELIVERED', CURRENT_DATE - 5, CURRENT_DATE - 1),
    ('ORD1047', 'C010', 'Pooja Gupta', 'Smartphone', 14999.00, 'DELIVERED', CURRENT_DATE - 21, CURRENT_DATE - 17),
    ('ORD1048', 'C010', 'Pooja Gupta', 'Bluetooth Speaker', 1999.00, 'SHIPPED', CURRENT_DATE - 3, NULL),
    ('ORD1049', 'C010', 'Pooja Gupta', 'Webcam', 2299.00, 'PROCESSING', CURRENT_DATE - 2, NULL),
    ('ORD1050', 'C010', 'Pooja Gupta', 'Tablet', 18999.00, 'OUT_FOR_DELIVERY', CURRENT_DATE - 3, NULL),
    ('ORD1051', 'C011', 'Karan Malhotra', 'Wireless Headphones', 2499.00, 'DELIVERED', CURRENT_DATE - 7, CURRENT_DATE - 2),
    ('ORD1052', 'C011', 'Karan Malhotra', 'USB-C Charger', 1299.00, 'DELIVERED', CURRENT_DATE - 23, CURRENT_DATE - 18),
    ('ORD1053', 'C011', 'Karan Malhotra', 'Power Bank', 1799.00, 'SHIPPED', CURRENT_DATE - 4, NULL),
    ('ORD1054', 'C011', 'Karan Malhotra', 'Earbuds', 1999.00, 'PROCESSING', CURRENT_DATE - 1, NULL),
    ('ORD1055', 'C011', 'Karan Malhotra', 'Smartphone', 14999.00, 'CANCELLED', CURRENT_DATE - 4, NULL),
    ('ORD1056', 'C012', 'Isha Trivedi', 'Wireless Mouse', 899.00, 'DELIVERED', CURRENT_DATE - 9, CURRENT_DATE - 3),
    ('ORD1057', 'C012', 'Isha Trivedi', 'Smartwatch', 3999.00, 'DELIVERED', CURRENT_DATE - 25, CURRENT_DATE - 19),
    ('ORD1058', 'C012', 'Isha Trivedi', 'Monitor', 11999.00, 'SHIPPED', CURRENT_DATE - 5, NULL),
    ('ORD1059', 'C012', 'Isha Trivedi', 'Wireless Headphones', 2499.00, 'PROCESSING', CURRENT_DATE - 2, NULL),
    ('ORD1060', 'C012', 'Isha Trivedi', 'USB-C Charger', 1299.00, 'OUT_FOR_DELIVERY', CURRENT_DATE - 5, NULL),
    ('ORD1061', 'C013', 'Dev Patel', 'Laptop', 45999.00, 'DELIVERED', CURRENT_DATE - 7, CURRENT_DATE - 4),
    ('ORD1062', 'C013', 'Dev Patel', 'USB-C Hub', 1499.00, 'DELIVERED', CURRENT_DATE - 24, CURRENT_DATE - 20),
    ('ORD1063', 'C013', 'Dev Patel', 'External SSD', 5999.00, 'SHIPPED', CURRENT_DATE - 3, NULL),
    ('ORD1064', 'C013', 'Dev Patel', 'Wireless Mouse', 899.00, 'PROCESSING', CURRENT_DATE - 1, NULL),
    ('ORD1065', 'C013', 'Dev Patel', 'Smartwatch', 3999.00, 'CANCELLED', CURRENT_DATE - 2, NULL),
    ('ORD1066', 'C014', 'Riya Kapoor', 'Webcam', 2299.00, 'DELIVERED', CURRENT_DATE - 9, CURRENT_DATE - 5),
    ('ORD1067', 'C014', 'Riya Kapoor', 'Tablet', 18999.00, 'DELIVERED', CURRENT_DATE - 26, CURRENT_DATE - 21),
    ('ORD1068', 'C014', 'Riya Kapoor', 'Mechanical Keyboard', 3499.00, 'SHIPPED', CURRENT_DATE - 4, NULL),
    ('ORD1069', 'C014', 'Riya Kapoor', 'Laptop', 45999.00, 'PROCESSING', CURRENT_DATE - 2, NULL),
    ('ORD1070', 'C014', 'Riya Kapoor', 'USB-C Hub', 1499.00, 'OUT_FOR_DELIVERY', CURRENT_DATE - 3, NULL),
    ('ORD1071', 'C015', 'Manav Shah', 'Earbuds', 1999.00, 'DELIVERED', CURRENT_DATE - 11, CURRENT_DATE - 6),
    ('ORD1072', 'C015', 'Manav Shah', 'Smartphone', 14999.00, 'DELIVERED', CURRENT_DATE - 28, CURRENT_DATE - 22),
    ('ORD1073', 'C015', 'Manav Shah', 'Bluetooth Speaker', 1999.00, 'SHIPPED', CURRENT_DATE - 5, NULL),
    ('ORD1074', 'C015', 'Manav Shah', 'Webcam', 2299.00, 'PROCESSING', CURRENT_DATE - 1, NULL),
    ('ORD1075', 'C015', 'Manav Shah', 'Tablet', 18999.00, 'CANCELLED', CURRENT_DATE - 4, NULL),
    ('ORD1076', 'C016', 'Kavya Nair', 'Wireless Headphones', 2499.00, 'DELIVERED', CURRENT_DATE - 13, CURRENT_DATE - 7),
    ('ORD1077', 'C016', 'Kavya Nair', 'USB-C Charger', 1299.00, 'DELIVERED', CURRENT_DATE - 12, CURRENT_DATE - 8),
    ('ORD1078', 'C016', 'Kavya Nair', 'Power Bank', 1799.00, 'SHIPPED', CURRENT_DATE - 3, NULL),
    ('ORD1079', 'C016', 'Kavya Nair', 'Earbuds', 1999.00, 'PROCESSING', CURRENT_DATE - 2, NULL),
    ('ORD1080', 'C016', 'Kavya Nair', 'Smartphone', 14999.00, 'OUT_FOR_DELIVERY', CURRENT_DATE - 5, NULL),
    ('ORD1081', 'C017', 'Aditya Jain', 'Wireless Mouse', 899.00, 'DELIVERED', CURRENT_DATE - 3, CURRENT_DATE - 0),
    ('ORD1082', 'C017', 'Aditya Jain', 'Smartwatch', 3999.00, 'DELIVERED', CURRENT_DATE - 14, CURRENT_DATE - 9),
    ('ORD1083', 'C017', 'Aditya Jain', 'Monitor', 11999.00, 'SHIPPED', CURRENT_DATE - 4, NULL),
    ('ORD1084', 'C017', 'Aditya Jain', 'Wireless Headphones', 2499.00, 'PROCESSING', CURRENT_DATE - 1, NULL),
    ('ORD1085', 'C017', 'Aditya Jain', 'USB-C Charger', 1299.00, 'CANCELLED', CURRENT_DATE - 2, NULL),
    ('ORD1086', 'C018', 'Meera Iyer', 'Laptop', 45999.00, 'DELIVERED', CURRENT_DATE - 5, CURRENT_DATE - 1),
    ('ORD1087', 'C018', 'Meera Iyer', 'USB-C Hub', 1499.00, 'DELIVERED', CURRENT_DATE - 16, CURRENT_DATE - 10),
    ('ORD1088', 'C018', 'Meera Iyer', 'External SSD', 5999.00, 'SHIPPED', CURRENT_DATE - 5, NULL),
    ('ORD1089', 'C018', 'Meera Iyer', 'Wireless Mouse', 899.00, 'PROCESSING', CURRENT_DATE - 2, NULL),
    ('ORD1090', 'C018', 'Meera Iyer', 'Smartwatch', 3999.00, 'OUT_FOR_DELIVERY', CURRENT_DATE - 3, NULL),
    ('ORD1091', 'C019', 'Nikhil Yadav', 'Webcam', 2299.00, 'DELIVERED', CURRENT_DATE - 7, CURRENT_DATE - 2),
    ('ORD1092', 'C019', 'Nikhil Yadav', 'Tablet', 18999.00, 'DELIVERED', CURRENT_DATE - 15, CURRENT_DATE - 11),
    ('ORD1093', 'C019', 'Nikhil Yadav', 'Mechanical Keyboard', 3499.00, 'SHIPPED', CURRENT_DATE - 3, NULL),
    ('ORD1094', 'C019', 'Nikhil Yadav', 'Laptop', 45999.00, 'PROCESSING', CURRENT_DATE - 1, NULL),
    ('ORD1095', 'C019', 'Nikhil Yadav', 'USB-C Hub', 1499.00, 'CANCELLED', CURRENT_DATE - 4, NULL),
    ('ORD1096', 'C020', 'Diya Sharma', 'Earbuds', 1999.00, 'DELIVERED', CURRENT_DATE - 9, CURRENT_DATE - 3),
    ('ORD1097', 'C020', 'Diya Sharma', 'Smartphone', 14999.00, 'DELIVERED', CURRENT_DATE - 17, CURRENT_DATE - 12),
    ('ORD1098', 'C020', 'Diya Sharma', 'Bluetooth Speaker', 1999.00, 'SHIPPED', CURRENT_DATE - 4, NULL),
    ('ORD1099', 'C020', 'Diya Sharma', 'Webcam', 2299.00, 'PROCESSING', CURRENT_DATE - 2, NULL),
    ('ORD1100', 'C020', 'Diya Sharma', 'Tablet', 18999.00, 'OUT_FOR_DELIVERY', CURRENT_DATE - 5, NULL)
ON CONFLICT (order_id) DO NOTHING;

COMMIT;

-- Optional verification queries (run separately):
-- SELECT COUNT(*) FROM orders;
-- SELECT order_status, COUNT(*) FROM orders GROUP BY order_status;
-- SELECT * FROM orders WHERE customer_id = 'C001' ORDER BY order_id;

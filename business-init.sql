-- Business database schema and sample data
-- This database contains business data that can be analyzed in Metabase
-- Note: Metabase's internal database is separate (metabase-postgres)

-- Create products table
CREATE TABLE IF NOT EXISTS products (
    product_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    stock_quantity INTEGER NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create customers table
CREATE TABLE IF NOT EXISTS customers (
    customer_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    city VARCHAR(50),
    country VARCHAR(50),
    registration_date DATE NOT NULL,
    customer_segment VARCHAR(20) CHECK (customer_segment IN ('Premium', 'Standard', 'Basic'))
);

-- Create orders table
CREATE TABLE IF NOT EXISTS orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INTEGER REFERENCES customers(customer_id),
    order_date TIMESTAMP NOT NULL,
    status VARCHAR(20) CHECK (status IN ('Pending', 'Completed', 'Cancelled', 'Shipped')),
    total_amount DECIMAL(10, 2) NOT NULL,
    shipping_cost DECIMAL(10, 2) DEFAULT 0
);

-- Create order_items table
CREATE TABLE IF NOT EXISTS order_items (
    item_id SERIAL PRIMARY KEY,
    order_id INTEGER REFERENCES orders(order_id),
    product_id INTEGER REFERENCES products(product_id),
    quantity INTEGER NOT NULL,
    unit_price DECIMAL(10, 2) NOT NULL,
    subtotal DECIMAL(10, 2) GENERATED ALWAYS AS (quantity * unit_price) STORED
);

-- Create employees table
CREATE TABLE IF NOT EXISTS employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    department VARCHAR(50),
    salary DECIMAL(10, 2),
    hire_date DATE NOT NULL,
    manager_id INTEGER REFERENCES employees(employee_id)
);

-- Insert sample products
INSERT INTO products (name, category, price, stock_quantity) VALUES
    ('Laptop Pro 15"', 'Electronics', 1299.99, 45),
    ('Wireless Mouse', 'Accessories', 29.99, 150),
    ('Mechanical Keyboard', 'Accessories', 89.99, 80),
    ('USB-C Hub', 'Accessories', 49.99, 120),
    ('4K Monitor 27"', 'Electronics', 399.99, 30),
    ('Standing Desk', 'Furniture', 299.99, 25),
    ('Ergonomic Chair', 'Furniture', 249.99, 35),
    ('Noise Cancelling Headphones', 'Electronics', 199.99, 60),
    ('Webcam HD', 'Electronics', 79.99, 90),
    ('External SSD 1TB', 'Storage', 129.99, 70),
    ('HDMI Cable', 'Accessories', 19.99, 200),
    ('Laptop Stand', 'Accessories', 39.99, 110),
    ('Bluetooth Speaker', 'Electronics', 89.99, 55),
    ('Wireless Charger', 'Accessories', 34.99, 130),
    ('Tablet 10"', 'Electronics', 449.99, 40);

-- Insert sample customers
INSERT INTO customers (first_name, last_name, email, city, country, registration_date, customer_segment) VALUES
    ('John', 'Smith', 'john.smith@email.com', 'New York', 'USA', '2023-01-15', 'Premium'),
    ('Emma', 'Johnson', 'emma.johnson@email.com', 'London', 'UK', '2023-02-20', 'Standard'),
    ('Michael', 'Brown', 'michael.brown@email.com', 'Toronto', 'Canada', '2023-03-10', 'Premium'),
    ('Sarah', 'Davis', 'sarah.davis@email.com', 'Sydney', 'Australia', '2023-04-05', 'Basic'),
    ('David', 'Wilson', 'david.wilson@email.com', 'Berlin', 'Germany', '2023-05-12', 'Standard'),
    ('Lisa', 'Martinez', 'lisa.martinez@email.com', 'Madrid', 'Spain', '2023-06-18', 'Premium'),
    ('James', 'Taylor', 'james.taylor@email.com', 'Chicago', 'USA', '2023-07-22', 'Standard'),
    ('Maria', 'Garcia', 'maria.garcia@email.com', 'Barcelona', 'Spain', '2023-08-30', 'Basic'),
    ('Robert', 'Anderson', 'robert.anderson@email.com', 'Vancouver', 'Canada', '2023-09-14', 'Premium'),
    ('Jennifer', 'Thomas', 'jennifer.thomas@email.com', 'Melbourne', 'Australia', '2023-10-28', 'Standard'),
    ('William', 'Jackson', 'william.jackson@email.com', 'Los Angeles', 'USA', '2023-11-05', 'Premium'),
    ('Patricia', 'White', 'patricia.white@email.com', 'Manchester', 'UK', '2023-12-10', 'Basic'),
    ('Richard', 'Harris', 'richard.harris@email.com', 'Dublin', 'Ireland', '2024-01-15', 'Standard'),
    ('Linda', 'Clark', 'linda.clark@email.com', 'Amsterdam', 'Netherlands', '2024-02-20', 'Premium'),
    ('Joseph', 'Lewis', 'joseph.lewis@email.com', 'Paris', 'France', '2024-03-25', 'Standard');

-- Insert sample employees
INSERT INTO employees (first_name, last_name, email, department, salary, hire_date, manager_id) VALUES
    ('Alice', 'Roberts', 'alice.roberts@company.com', 'Management', 95000.00, '2020-01-10', NULL),
    ('Bob', 'Thompson', 'bob.thompson@company.com', 'Sales', 65000.00, '2021-03-15', 1),
    ('Carol', 'Moore', 'carol.moore@company.com', 'Sales', 68000.00, '2021-05-20', 1),
    ('Daniel', 'Young', 'daniel.young@company.com', 'IT', 75000.00, '2020-06-01', 1),
    ('Eva', 'King', 'eva.king@company.com', 'IT', 72000.00, '2021-08-10', 1),
    ('Frank', 'Wright', 'frank.wright@company.com', 'Marketing', 70000.00, '2022-01-05', 1),
    ('Grace', 'Lopez', 'grace.lopez@company.com', 'Sales', 62000.00, '2022-04-12', 2),
    ('Henry', 'Hill', 'henry.hill@company.com', 'IT', 70000.00, '2022-07-18', 4),
    ('Ivy', 'Scott', 'ivy.scott@company.com', 'Marketing', 68000.00, '2023-02-14', 6),
    ('Jack', 'Green', 'jack.green@company.com', 'Sales', 60000.00, '2023-06-20', 3);

-- Insert sample orders
INSERT INTO orders (customer_id, order_date, status, total_amount, shipping_cost) VALUES
    (1, '2024-01-05 10:30:00', 'Completed', 1299.99, 25.00),
    (2, '2024-01-10 14:20:00', 'Completed', 119.96, 10.00),
    (3, '2024-01-15 09:15:00', 'Shipped', 649.98, 30.00),
    (4, '2024-01-20 16:45:00', 'Completed', 49.99, 5.00),
    (1, '2024-02-01 11:00:00', 'Completed', 199.99, 15.00),
    (5, '2024-02-05 13:30:00', 'Completed', 89.99, 8.00),
    (6, '2024-02-10 10:20:00', 'Pending', 299.99, 20.00),
    (2, '2024-02-15 15:10:00', 'Completed', 174.98, 12.00),
    (7, '2024-02-20 09:45:00', 'Shipped', 399.99, 25.00),
    (8, '2024-02-25 12:00:00', 'Completed', 89.99, 8.00),
    (9, '2024-03-01 14:30:00', 'Completed', 549.98, 30.00),
    (3, '2024-03-05 10:15:00', 'Completed', 129.99, 10.00),
    (10, '2024-03-10 16:00:00', 'Completed', 29.99, 5.00),
    (11, '2024-03-15 11:30:00', 'Shipped', 1329.98, 35.00),
    (12, '2024-03-20 13:45:00', 'Completed', 39.99, 6.00),
    (13, '2024-03-25 09:20:00', 'Pending', 89.99, 8.00),
    (14, '2024-04-01 15:00:00', 'Completed', 79.99, 7.00),
    (15, '2024-04-05 11:15:00', 'Completed', 449.99, 22.00),
    (5, '2024-04-10 14:00:00', 'Completed', 34.99, 5.00),
    (1, '2024-04-15 10:30:00', 'Completed', 249.99, 18.00),
    (6, '2024-04-20 12:45:00', 'Cancelled', 1299.99, 25.00),
    (7, '2024-04-25 09:00:00', 'Completed', 199.99, 15.00),
    (8, '2024-05-01 16:20:00', 'Completed', 89.99, 8.00),
    (2, '2024-05-05 13:30:00', 'Shipped', 399.99, 25.00),
    (9, '2024-05-10 11:00:00', 'Completed', 174.98, 12.00);

-- Insert sample order items
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
    (1, 1, 1, 1299.99),
    (2, 2, 2, 29.99),
    (2, 3, 1, 89.99),
    (3, 4, 2, 49.99),
    (3, 5, 1, 399.99),
    (4, 4, 1, 49.99),
    (5, 8, 1, 199.99),
    (6, 3, 1, 89.99),
    (7, 6, 1, 299.99),
    (8, 3, 1, 89.99),
    (8, 4, 1, 49.99),
    (8, 11, 1, 19.99),
    (9, 5, 1, 399.99),
    (10, 3, 1, 89.99),
    (11, 4, 2, 49.99),
    (11, 5, 1, 399.99),
    (12, 10, 1, 129.99),
    (13, 2, 1, 29.99),
    (14, 1, 1, 1299.99),
    (14, 2, 1, 29.99),
    (15, 12, 1, 39.99),
    (16, 3, 1, 89.99),
    (17, 9, 1, 79.99),
    (18, 15, 1, 449.99),
    (19, 14, 1, 34.99),
    (20, 7, 1, 249.99),
    (21, 1, 1, 1299.99),
    (22, 8, 1, 199.99),
    (23, 13, 1, 89.99),
    (24, 5, 1, 399.99),
    (25, 3, 1, 89.99),
    (25, 4, 1, 49.99),
    (25, 11, 1, 19.99);

-- Create indexes for better query performance
CREATE INDEX IF NOT EXISTS idx_orders_customer_id ON orders(customer_id);
CREATE INDEX IF NOT EXISTS idx_orders_order_date ON orders(order_date);
CREATE INDEX IF NOT EXISTS idx_orders_status ON orders(status);
CREATE INDEX IF NOT EXISTS idx_order_items_order_id ON order_items(order_id);
CREATE INDEX IF NOT EXISTS idx_order_items_product_id ON order_items(product_id);
CREATE INDEX IF NOT EXISTS idx_products_category ON products(category);
CREATE INDEX IF NOT EXISTS idx_customers_country ON customers(country);
CREATE INDEX IF NOT EXISTS idx_employees_department ON employees(department);

-- Create a view for order summary
CREATE OR REPLACE VIEW order_summary AS
SELECT 
    o.order_id,
    o.order_date,
    o.status,
    o.total_amount,
    o.shipping_cost,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.city,
    c.country,
    c.customer_segment,
    COUNT(oi.item_id) AS item_count
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
LEFT JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_id, o.order_date, o.status, o.total_amount, o.shipping_cost, 
         c.first_name, c.last_name, c.city, c.country, c.customer_segment;

-- Create a view for sales by product
CREATE OR REPLACE VIEW sales_by_product AS
SELECT 
    p.product_id,
    p.name,
    p.category,
    p.price,
    SUM(oi.quantity) AS total_quantity_sold,
    SUM(oi.subtotal) AS total_revenue,
    COUNT(DISTINCT oi.order_id) AS number_of_orders
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.name, p.category, p.price;

-- Create a view for customer lifetime value
CREATE OR REPLACE VIEW customer_lifetime_value AS
SELECT 
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.customer_segment,
    c.registration_date,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(o.total_amount) AS lifetime_value,
    AVG(o.total_amount) AS average_order_value,
    MIN(o.order_date) AS first_order_date,
    MAX(o.order_date) AS last_order_date
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.customer_segment, c.registration_date;


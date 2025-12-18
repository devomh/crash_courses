-- Create the customers table
CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(100),
    country VARCHAR(50),
    signup_date DATE
);

-- Insert 20 customers
INSERT INTO customers VALUES
(1, 'Alice Johnson', 'alice.j@example.com', 'USA', '2023-01-15'),
(2, 'Bob Smith', 'bob.smith@test.co.uk', 'UK', '2023-02-10'),
(3, 'Charlie Brown', 'charlie.b@example.com', 'Canada', '2023-03-05'),
(4, 'Diana Prince', 'diana.p@test.com', 'USA', '2023-03-20'),
(5, 'Evan Wright', 'evan.w@example.com', 'Australia', '2023-04-12'),
(6, 'Fiona Gallagher', 'fiona.g@test.co.uk', 'UK', '2023-05-01'),
(7, 'George Miller', 'george.m@example.com', 'USA', '2023-05-15'),
(8, 'Hannah Baker', 'hannah.b@test.com', 'Canada', '2023-06-08'),
(9, 'Ian Curtis', 'ian.c@example.com', 'UK', '2023-06-25'),
(10, 'Julia Roberts', 'julia.r@test.com', 'USA', '2023-07-04'),
(11, 'Kevin Hart', 'kevin.h@example.com', 'Australia', '2023-07-20'),
(12, 'Laura Croft', 'laura.c@test.co.uk', 'UK', '2023-08-11'),
(13, 'Mike Ross', 'mike.r@example.com', 'USA', '2023-08-30'),
(14, 'Nancy Wheeler', 'nancy.w@test.com', 'Canada', '2023-09-15'),
(15, 'Oscar Wilde', 'oscar.w@example.com', 'UK', '2023-10-01'),
(16, 'Paul Rudd', 'paul.r@test.com', 'USA', '2023-10-20'),
(17, 'Quincy Jones', 'quincy.j@example.com', 'USA', '2023-11-05'),
(18, 'Rachel Green', 'rachel.g@test.com', 'Canada', '2023-11-15'),
(19, 'Steve Rogers', 'steve.r@example.com', 'USA', '2023-12-01'),
(20, 'Tina Fey', 'tina.f@test.com', 'Australia', '2023-12-10');

-- Create the orders table
CREATE TABLE orders (
    order_id INTEGER PRIMARY KEY,
    customer_id INTEGER,
    order_date DATE,
    total_amount DECIMAL(10, 2),
    status VARCHAR(20)
    -- Foreign key constraint omitted for simplicity in DuckDB/SQLite fast setups, 
    -- but conceptually customer_id links to customers(customer_id)
);

-- Insert 30 orders
INSERT INTO orders VALUES
(101, 1, '2024-01-05', 120.50, 'Completed'),
(102, 2, '2024-01-07', 450.00, 'Shipped'),
(103, 1, '2024-01-10', 89.99, 'Completed'),
(104, 3, '2024-01-12', 25.00, 'Returned'),
(105, 4, '2024-01-15', 550.75, 'Completed'),
(106, 5, '2024-01-18', 35.50, 'Completed'),
(107, 1, '2024-01-20', 12.00, 'Completed'),
(108, 6, '2024-01-22', 78.25, 'Shipped'),
(109, 2, '2024-01-25', 150.00, 'Completed'),
(110, 7, '2024-01-28', 299.99, 'Processing'),
(111, 8, '2024-01-30', 45.00, 'Completed'),
(112, 9, '2024-02-01', 110.00, 'Shipped'),
(113, 3, '2024-02-03', 65.50, 'Completed'),
(114, 10, '2024-02-05', 899.00, 'Processing'),
(115, 11, '2024-02-07', 22.50, 'Completed'),
(116, 12, '2024-02-10', 500.00, 'Shipped'),
(117, 13, '2024-02-12', 15.75, 'Completed'),
(118, 4, '2024-02-14', 120.00, 'Completed'),
(119, 14, '2024-02-16', 34.99, 'Returned'),
(120, 15, '2024-02-18', 210.50, 'Completed'),
(121, 1, '2024-02-20', 55.00, 'Completed'),
(122, 16, '2024-02-22', 1200.00, 'Processing'),
(123, 17, '2024-02-24', 45.00, 'Completed'),
(124, 18, '2024-02-25', 88.00, 'Shipped'),
(125, 19, '2024-02-26', 150.25, 'Completed'),
(126, 20, '2024-02-27', 30.00, 'Completed'),
(127, 2, '2024-02-28', 75.00, 'Completed'),
(128, 5, '2024-02-29', 11.99, 'Completed'),
(129, 6, '2024-03-01', 99.00, 'Processing'),
(130, 8, '2024-03-02', 250.00, 'Completed');

# Module 3: Relational Power (Joins)

Real-world data is rarely stored in a single table. To answer complex questions, you need to combine data from multiple tables. This is done using **Joins**.

## 1. Setup
Run the following cell to set up the database.

```python
# Install requirements
%pip install duckdb-engine jupysql -q

# Load the SQL extension
%load_ext sql
%config SqlMagic.displaycon = False
%config SqlMagic.feedback = False
%config SqlMagic.displaylimit = 0

import duckdb

# Connect to an in-memory DuckDB database
con = duckdb.connect()

# Load and execute the 'data.sql' script
try:
    with open('data.sql', 'r') as f:
        sql_script = f.read()
        con.execute(sql_script)
    print("Database initialized successfully.")
except FileNotFoundError:
    print("Error: data.sql not found. Please ensure the file is in the same directory.")

# Connect JupySQL to the native connection
%sql con
```

## 2. INNER JOIN
The `INNER JOIN` returns only rows where there is a match in *both* tables.

**Question:** Show me every order along with the name of the customer who placed it.

```python
%%sql
SELECT 
    customers.name, 
    orders.order_id, 
    orders.order_date, 
    orders.total_amount
FROM orders
INNER JOIN customers 
    ON orders.customer_id = customers.customer_id
LIMIT 5;
```

⚡ **Tip:** Before and after joins, check your row counts with `SELECT COUNT(*) FROM table`. If an `INNER JOIN` returns far fewer rows than expected, you might have a data quality issue (mismatched IDs, typos, etc.).

## 3. LEFT JOIN
The `LEFT JOIN` returns *all* rows from the left table, and matching rows from the right table. If there is no match, the result is `NULL` for the right table's columns.

**Why use it?** It's crucial for finding "missing" data (e.g., customers who have *never* placed an order).

**Question:** List all customers and their orders. Include customers who haven't placed any orders yet.

```python
%%sql
SELECT 
    customers.name, 
    orders.order_id,
    orders.total_amount
FROM customers -- This is the LEFT table
LEFT JOIN orders 
    ON customers.customer_id = orders.customer_id
ORDER BY customers.name
LIMIT 10;
```

💡 **Data Science Note:** LEFT JOINs are essential for churn analysis and conversion metrics. They help you identify customers who signed up but never purchased, users who viewed but didn't convert, or any "drop-off" in your funnel - critical insights for product and marketing decisions.

⚠️ **Watch out:** If the right table has multiple matching rows, LEFT JOIN will create duplicate rows from the left table. For example, one customer with three orders will appear three times. Always check if this is expected for your analysis.

## 4. Multi-Table Analysis
Now we can answer questions like "Total revenue per Country".

```python
%%sql
SELECT 
    customers.country, 
    SUM(orders.total_amount) as country_revenue
FROM customers
JOIN orders 
    ON customers.customer_id = orders.customer_id
GROUP BY customers.country
ORDER BY country_revenue DESC;
```

## 5. Exercises

### Exercise 1
Write a query to find the email address of every customer who has placed an order with a `total_amount` greater than 500.

```python
%%sql
-- Your code here

```

### Exercise 2
Find customers who have **never** placed an order. (Hint: Use a `LEFT JOIN` and look for `NULL` in the order columns).

```python
%%sql
-- Your code here

```

### Exercise 3
Calculate the average order value for each country.

```python
%%sql
-- Your code here

```

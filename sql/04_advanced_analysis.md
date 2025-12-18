# Module 4: Advanced Analysis

In this module, we will cover powerful tools that allow you to perform complex logic and multi-step analysis within a single query.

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

## 2. CASE Statements
The `CASE` statement acts like an `if-then-else` block inside your SQL query. It is commonly used to create categories or bins.

**Question:** Categorize orders into 'Small', 'Medium', and 'Large' based on their amount.

```python
%%sql
SELECT 
    order_id, 
    total_amount,
    CASE 
        WHEN total_amount < 50 THEN 'Small'
        WHEN total_amount BETWEEN 50 AND 200 THEN 'Medium'
        ELSE 'Large' 
    END as order_category
FROM orders
LIMIT 10;
```

💡 **Data Science Note:** CASE statements are essential for feature engineering in machine learning. Use them to bin continuous variables (age groups, price ranges), create binary flags (is_high_value, is_active), or combine multiple conditions into categorical features that models can use.

## 3. Subqueries
A subquery is a query nested inside another query.

**Question:** Find all orders that are larger than the *average* order amount.

```python
%%sql
SELECT * 
FROM orders
WHERE total_amount > (
    SELECT AVG(total_amount) 
    FROM orders
);
```

## 4. Common Table Expressions (CTEs)
CTEs (defined using `WITH`) allow you to name a temporary result set. They are often cleaner and easier to read than subqueries.

**Question:** Find the total revenue per country, and then only show countries with revenue over $1000.

```python
%%sql
WITH CountryRevenue AS (
    SELECT 
        c.country, 
        SUM(o.total_amount) as total_revenue
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    GROUP BY c.country
)
SELECT * 
FROM CountryRevenue
WHERE total_revenue > 1000;
```

⚡ **Tip:** Use CTEs when you need to reference a result multiple times or when your query is complex. Use subqueries for simple, one-time calculations. CTEs make queries more readable and easier to debug, especially when building multi-step analyses.

## 5. Exercises

### Exercise 1
Use a `CASE` statement to categorize customers based on their country:
*   'USA' or 'Canada' -> 'North America'
*   'UK' -> 'Europe'
*   Else -> 'Other'

```python
%%sql
-- Your code here

```

### Exercise 2
Use a CTE to first calculate the total number of orders per customer, and then select only those customers who have placed more than 2 orders.

```python
%%sql
-- Your code here

```

### Exercise 3 (Challenge)
Find the customer who placed the single largest order (using a subquery or CTE).

```python
%%sql
-- Your code here

```

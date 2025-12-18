# Module 2: Aggregation & Grouping (Summarizing Data)

In this module, we move from looking at individual rows to summarizing entire datasets. This is where Data Science begins: finding patterns, averages, and totals.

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

## 2. Aggregate Functions
Aggregate functions perform a calculation on a set of values and return a single value.

*   `COUNT(*)`: Counts the number of rows.
*   `SUM(column)`: Adds up the values in a column.
*   `AVG(column)`: Calculates the average.
*   `MIN(column)`: Finds the minimum value.
*   `MAX(column)`: Finds the maximum value.

### Basic Aggregation
How many orders have we received, and what is the total revenue?

```python
%%sql
SELECT 
    COUNT(*) as total_orders,
    SUM(total_amount) as total_revenue,
    AVG(total_amount) as average_order_value
FROM orders;
```

## 3. Grouping Data (GROUP BY)
Often, you want to aggregate data *per category*. For example, "total revenue *per country*" or "number of orders *per status*".

### Group By Single Column
Count the number of orders for each status.

```python
%%sql
SELECT status, COUNT(*) as order_count
FROM orders
GROUP BY status;
```

### Group By Multiple Columns
(Note: Since our `orders` table doesn't have `country`, we'll stick to `status` or `customer_id` for now. We will learn to join tables in the next module!)

Calculate the total spending for each customer.

```python
%%sql
SELECT customer_id, SUM(total_amount) as total_spent
FROM orders
GROUP BY customer_id
ORDER BY total_spent DESC
LIMIT 5;
```

⚡ **Tip:** SQL processes `WHERE` before `GROUP BY`. Always filter individual rows with `WHERE` first to reduce the data being aggregated - it's more efficient than filtering after grouping.

## 4. Filtering Aggregates (HAVING)
If you want to filter *after* aggregating (e.g., "show me customers who spent more than $500"), you cannot use `WHERE`. You must use `HAVING`.

*   `WHERE`: Filters rows *before* grouping.
*   `HAVING`: Filters groups *after* grouping.

Find customers who have spent more than $1,000.

```python
%%sql
SELECT customer_id, SUM(total_amount) as total_spent
FROM orders
GROUP BY customer_id
HAVING SUM(total_amount) > 1000;
```

⚠️ **Watch out:** A common mistake is trying to use `WHERE SUM(total_amount) > 1000` - this will fail! Use `HAVING` for conditions on aggregate functions, and `WHERE` for conditions on individual rows.

## 5. Date Aggregation
Data scientists often work with time series. You can extract parts of a date to group by month or year.

Count the number of customers who signed up in each month of 2023.

```python
%%sql
-- STRFTIME converts a date to a string format. '%Y-%m' gives us '2023-01', etc.
SELECT 
    STRFTIME(signup_date, '%Y-%m') as signup_month, 
    COUNT(*) as new_customers
FROM customers
GROUP BY signup_month
ORDER BY signup_month;
```

## 6. Exercises

### Exercise 1
Calculate the lowest (`MIN`) and highest (`MAX`) `total_amount` across all orders.

```python
%%sql
-- Your code here

```

### Exercise 2
Find the average `total_amount` for orders with the status 'Completed'.

```python
%%sql
-- Your code here

```

### Exercise 3
Count how many customers are in each `country`.

```python
%%sql
-- Your code here

```

### Exercise 4
Find the countries that have more than 3 customers.

```python
%%sql
-- Your code here

```

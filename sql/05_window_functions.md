# Module 5: Window Functions (Analytical Powerhouse)

Window functions allow you to perform calculations across a set of rows that are related to the current row. Unlike `GROUP BY`, which collapses rows, window functions keep the original rows intact while adding aggregate information.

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

💡 **Data Science Note:** Window functions are the analytical powerhouse of SQL. They're essential for cohort analysis, calculating moving averages, identifying trends, computing period-over-period growth, and ranking items within groups - all while keeping your data at the row level for further analysis or visualization.

## 2. RANK and DENSE_RANK
Ranking allows you to assign a position to a row based on a value.

*   `RANK()`: Skips numbers if there's a tie (1, 2, 2, 4).
*   `DENSE_RANK()`: Does not skip numbers (1, 2, 2, 3).
*   `ROW_NUMBER()`: Unique number for every row (1, 2, 3, 4).

**Question:** Rank orders by `total_amount` from highest to lowest.

```python
%%sql
SELECT 
    order_id, 
    total_amount,
    RANK() OVER (ORDER BY total_amount DESC) as rank_val
FROM orders
LIMIT 10;
```

## 3. Partitioning (PARTITION BY)
You can reset the rank (or any calculation) for specific groups.

**Question:** Rank orders by amount *within each customer's history*. The largest order for *each customer* gets rank 1.

```python
%%sql
SELECT 
    customer_id, 
    order_id, 
    total_amount,
    RANK() OVER (PARTITION BY customer_id ORDER BY total_amount DESC) as customer_rank
FROM orders
ORDER BY customer_id, customer_rank
LIMIT 15;
```

⚡ **Tip:** For complex window functions with large datasets, use `EXPLAIN ANALYZE` to check query performance. Partitioning reduces the window size and speeds up calculations compared to computing over the entire table.

## 4. Running Totals
You can calculate cumulative sums using `SUM() OVER (...)`.

**Question:** Calculate a running total of revenue over time.

```python
%%sql
SELECT 
    order_date, 
    total_amount,
    SUM(total_amount) OVER (ORDER BY order_date) as running_total
FROM orders
ORDER BY order_date
LIMIT 10;
```

## 5. LAG and LEAD
These functions allow you to access data from the *previous* (`LAG`) or *next* (`LEAD`) row. This is perfect for calculating period-over-period growth or time differences.

**Question:** For each order, find the amount of the *previous* order by the same customer.

```python
%%sql
SELECT 
    customer_id, 
    order_date, 
    total_amount,
    LAG(total_amount) OVER (PARTITION BY customer_id ORDER BY order_date) as previous_order_amount
FROM orders
ORDER BY customer_id, order_date
LIMIT 15;
```

⚠️ **Watch out:** `LAG` and `LEAD` return `NULL` for the first/last rows (or when there's no previous/next row in a partition). Always handle these NULLs with `COALESCE` or filter them out, especially when calculating growth rates or differences.

## 6. Exercises

### Exercise 1
Rank customers by their total spending (highest spender is rank 1). Hint: You might need a CTE to aggregate first!

```python
%%sql
-- Your code here

```

### Exercise 2
Calculate the difference in days between a customer's current order and their previous order. (Hint: Use `LAG` on `order_date`, and remember you can subtract dates).

```python
%%sql
-- Your code here

```

### Exercise 3
Assign a `row_number` to every order, ordered by date.

```python
%%sql
-- Your code here

```

# Module 1: The Foundation (Retrieval & Filtering)

Welcome to the **SQL for Data Science** crash course! In this first module, we will cover the absolute basics of retrieving and filtering data. By the end of this lesson, you will be able to ask specific questions of your dataset and get precise answers.

## 1. Setup
First, we need to prepare our environment. We will use **DuckDB** (a fast, analytical database) and **JupySQL** (to run SQL directly in this notebook).

Run the following cell to install the necessary libraries and set up the database.

```python
# Install requirements
%pip install duckdb-engine jupysql -q

# Load the SQL extension
%load_ext sql
%config SqlMagic.displaycon = False
%config SqlMagic.feedback = False
%config SqlMagic.displaylimit = 0

import duckdb

# 1. Connect to an in-memory DuckDB database using the native Python API
con = duckdb.connect()

# 2. Load and execute the 'data.sql' script
# We read the file and run it directly through the native connection
try:
    with open('data.sql', 'r') as f:
        sql_script = f.read()
        con.execute(sql_script)
    print("Database initialized successfully.")
except FileNotFoundError:
    print("Error: data.sql not found. Please ensure the file is in the same directory.")

# 3. Connect JupySQL to this existing native connection
# We pass the variable name 'con' directly to %sql
%sql con
```

## 2. The SELECT Statement
The most fundamental command in SQL is `SELECT`. It allows you to choose which columns you want to see.

### Select All Columns
To select everything from a table, use the asterisk `*`.

```python
%%sql
SELECT * 
FROM customers 
LIMIT 5;
```

### Select Specific Columns
In Data Science, you rarely need *all* columns. Selecting only what you need is faster and cleaner.

⚡ **Tip:** Always use `SELECT column1, column2` instead of `SELECT *` in production queries. It's faster, uses less memory, and makes your code more maintainable.

```python
%%sql
SELECT name, email
FROM customers
LIMIT 5;
```

## 3. Filtering Data (WHERE)
Usually, you want to find specific rows that meet certain criteria. We use the `WHERE` clause for this.

### Basic Filtering
Find customers from the 'USA'.

```python
%%sql
SELECT * 
FROM customers 
WHERE country = 'USA';
```

### Logical Operators (AND, OR)
You can combine multiple conditions.
*   `AND`: Both conditions must be true.
*   `OR`: At least one condition must be true.

Find customers from the 'USA' who signed up after '2023-06-01'.

```python
%%sql
SELECT * 
FROM customers 
WHERE country = 'USA' 
  AND signup_date > '2023-06-01';
```

⚠️ **Watch out:** String comparisons in SQL are case-sensitive in many databases. If you need case-insensitive matching, use `UPPER()` or `LOWER()` functions: `WHERE LOWER(country) = 'usa'`.

### Pattern Matching (LIKE)
Use `LIKE` to search for patterns in text.
*   `%`: Matches any sequence of characters.
*   `_`: Matches a single character.

Find all customers whose email ends with `.com`.

```python
%%sql
SELECT name, email 
FROM customers 
WHERE email LIKE '%.com';
```

## 4. Sorting and Limiting (ORDER BY, LIMIT)
Data is not always stored in a useful order. Use `ORDER BY` to sort it.

*   `ASC`: Ascending (default)
*   `DESC`: Descending

Find the 5 most recent signups.

```python
%%sql
SELECT name, signup_date 
FROM customers 
ORDER BY signup_date DESC
LIMIT 5;
```

## 5. Handling NULL Values
In real datasets, missing data is common. SQL represents missing values as `NULL`. Understanding how to work with `NULL` is crucial for data analysis.

### What is NULL?
`NULL` means "unknown" or "missing" - it's not the same as zero or an empty string.

### Checking for NULL
Use `IS NULL` or `IS NOT NULL` to find missing values. You cannot use `= NULL` (it won't work!).

Find customers who might have missing data (in our dataset, all fields are populated, but here's the pattern):

```python
%%sql
-- This is how you'd check for NULL emails
SELECT *
FROM customers
WHERE email IS NULL;
```

### Handling NULL with COALESCE
`COALESCE` returns the first non-null value from a list. It's perfect for providing default values.

```python
%%sql
-- If total_amount were NULL, show 0 instead
SELECT
    order_id,
    COALESCE(total_amount, 0) as amount_or_zero
FROM orders
LIMIT 5;
```

💡 **Data Science Note:** When joining tables with LEFT JOIN, you'll often get NULLs for non-matching rows. Using `COALESCE` or checking `IS NULL` helps identify customers who never made a purchase, products with no sales, etc.

## 6. Exercises
Now it's your turn! Write the SQL queries to answer the following questions.

### Exercise 1
Select the `name` and `country` of all customers from 'UK'.

```python
%%sql
-- Your code here

```

### Exercise 2
Find all `orders` where the `total_amount` is greater than 100 AND the status is 'Completed'.

```python
%%sql
-- Your code here

```

### Exercise 3
Find the top 3 largest orders (by `total_amount`).

```python
%%sql
-- Your code here

```

### Exercise 4
Find all customers whose name starts with the letter 'J'.

```python
%%sql
-- Your code here

```

### Exercise 5
Find all orders with status 'Completed' and show the `total_amount`. If `total_amount` were NULL (it's not in our data), display 0 instead. (Hint: Use `COALESCE`).

```python
%%sql
-- Your code here

```

## 7. Common Errors & Quick Fixes
When learning SQL, you'll encounter errors. Here are the most common ones and how to fix them:

### 1. Syntax Errors (Missing Commas or Quotes)
**Error:** `SELECT name email FROM customers;`
**What it means:** SQL doesn't know where one column ends and another begins.
**Fix:** Add comma: `SELECT name, email FROM customers;`

### 2. Column or Table Name Typos
**Error:** `SELECT nam FROM customers;`
**What it means:** The column `nam` doesn't exist (should be `name`).
**Fix:** Double-check spelling. Use `DESCRIBE customers;` to see all column names.

### 3. Forgetting Quotes Around Strings
**Error:** `WHERE country = USA`
**What it means:** SQL thinks `USA` is a column name, not a value.
**Fix:** Add quotes: `WHERE country = 'USA'`

### 4. Case Sensitivity Issues
**Error:** Your query returns 0 rows even though you know the data exists.
**What it means:** `WHERE country = 'usa'` won't match `'USA'` in many databases.
**Fix:** Use `WHERE LOWER(country) = 'usa'` or match the exact case.

### 5. Forgetting WHERE Clause
**Error:** `DELETE FROM orders;` (deletes ALL orders!)
**What it means:** Without `WHERE`, operations affect the entire table.
**Fix:** Always use WHERE: `DELETE FROM orders WHERE order_id = 101;`

### 6. Using Aggregate Functions Without GROUP BY
**Error:** `SELECT country, COUNT(*) FROM customers;`
**What it means:** You're mixing row-level data with aggregates.
**Fix:** Add `GROUP BY country` when using aggregates.

### 7. Wrong Date Format
**Error:** `WHERE signup_date > '15-01-2023'`
**What it means:** SQL expects dates in `YYYY-MM-DD` format.
**Fix:** Use `WHERE signup_date > '2023-01-15'`

⚡ **Tip:** When debugging, simplify your query step by step. Start with `SELECT * FROM table LIMIT 5;` and add one clause at a time until you find the issue.

## Appendix: Useful Introspection Commands
When working with a new database, use these commands to explore the structure and data.

### 1. Exploring Structure
*   `SHOW TABLES;`: List all tables in the database.
*   `DESCRIBE customers;`: Show columns, data types, and nullability for the `customers` table.
*   `SHOW CREATE TABLE customers;`: Show the exact SQL query used to create the table.

### 2. Inspecting Data (DuckDB Specific)
*   `SUMMARIZE customers;`: A powerful tool that provides statistics (min, max, average, null percentage) for every column in a table, similar to Pandas' `.describe()`.

### 3. Query Debugging
*   `EXPLAIN SELECT * FROM customers;`: Shows the "Query Plan" — how the database intends to execute your query.
*   `EXPLAIN ANALYZE SELECT * FROM customers;`: Executes the query and shows exactly how long each step took.

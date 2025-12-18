# Module 6: Data Cleaning & Manipulation

Data is rarely clean. In this module, we will learn how to manipulate strings, dates, and data types to get your data ready for analysis.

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

💡 **Data Science Note:** Data cleaning is where data scientists spend 60-80% of their time. Messy strings, inconsistent dates, and wrong data types are the norm in real datasets. Master these SQL cleaning techniques to prepare data for analysis without round-tripping to Python.

## 2. String Manipulation
*   `UPPER()` / `LOWER()`: Change case.
*   `TRIM()`: Remove whitespace.
*   `SUBSTRING()`: Extract parts of a string.
*   `CONCAT()`: Join strings together.

**Question:** Create a "Full Name" column that reads "LAST NAME, First Name" (e.g., "SMITH, Bob").

```python
%%sql
-- Note: Our name column is "First Last". We need to split it.
-- This is a bit advanced for basic string functions, so let's just uppercase it for now
-- and pretend we have separate columns or use split functions if supported.
-- In DuckDB, we can use simple functions:

SELECT 
    UPPER(name) as upper_name,
    LOWER(email) as lower_email,
    LENGTH(name) as name_length
FROM customers
LIMIT 5;
```

**Advanced:** Extracting the domain from an email using `SPLIT_PART` (DuckDB specific) or `SUBSTRING` + `POSITION`.

```python
%%sql
SELECT 
    email,
    SPLIT_PART(email, '@', 2) as domain
FROM customers
LIMIT 5;
```

## 3. Date Functions
*   `DATE_TRUNC`: Round a date to a specific precision (month, year).
*   `DATE_DIFF` (or equivalent math): Calculate time between dates.
*   `EXTRACT`: Get specific parts (year, month, day).

**Question:** How many days has it been since each customer signed up (assuming today is '2024-01-01')?

```python
%%sql
SELECT 
    name, 
    signup_date, 
    CAST('2024-01-01' AS DATE) - signup_date as days_since_signup
FROM customers
LIMIT 5;
```

## 4. Casting Data Types
Sometimes a number is stored as text, or a date is stored as a string.

*   `CAST(column AS TYPE)`
*   `column::TYPE` (Postgres/DuckDB shorthand)

```python
%%sql
SELECT 
    total_amount, 
    CAST(total_amount AS INTEGER) as total_int,
    total_amount::TEXT as total_text
FROM orders
LIMIT 5;
```

⚠️ **Watch out:** Type conversion can fail if the data is incompatible. Casting `'hello'` to an integer will cause an error. Always test your CAST operations on a sample of data first, or use TRY_CAST (in some databases) which returns NULL instead of erroring.

## 5. COALESCE (Handling NULLs)
`COALESCE` returns the first non-null value in a list. It is perfect for replacing NULLs with a default value like 0.

```python
%%sql
SELECT 
    c.name,
    COALESCE(SUM(o.total_amount), 0) as total_spent
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.name
ORDER BY total_spent ASC
LIMIT 5;
```

## 6. Exercises

### Exercise 1
Extract the year from the `signup_date` column.

```python
%%sql
-- Your code here

```

### Exercise 2
Create a new column that combines the customer's name and country (e.g., "Alice Johnson (USA)").

```python
%%sql
-- Your code here

```

### Exercise 3
Find customers where the `domain` of their email is 'example.com'.

```python
%%sql
-- Your code here

```

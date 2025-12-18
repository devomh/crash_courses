# Module 7: Performance & Integration

In this final module, we will briefly touch on how to make your queries faster and how to bring SQL data into Python for further analysis with Pandas.

## 1. Setup
Run the following cell to set up the database.

```python
# Install requirements
%pip install duckdb-engine jupysql pandas -q

# Load the SQL extension
%load_ext sql
%config SqlMagic.displaycon = False
%config SqlMagic.feedback = False
%config SqlMagic.displaylimit = 0

import duckdb
import pandas as pd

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

## 2. Basic Query Optimization
While modern databases like DuckDB are fast, writing efficient SQL is still a good habit.

1.  **Select only what you need:** Avoid `SELECT *` in production. It wastes memory and bandwidth.
2.  **Filter early:** Use `WHERE` clauses to reduce the data size *before* joining or aggregating.
3.  **Indexing (Concept):** Indexes are like a "Table of Contents" for your data. They allow the database to find rows without scanning the entire table.

(Since we are using a small in-memory dataset, we can't demonstrate massive performance gains here, but the principles apply everywhere.)

⚡ **Tip:** Don't optimize prematurely. Measure query performance first (using `EXPLAIN ANALYZE`), identify actual bottlenecks, then optimize. A "slow" query that runs once a day might not need optimization, while a fast query that runs 10,000 times per hour definitely does.

## 3. SQL to Pandas
Data Scientists rarely stop at SQL. Usually, you query the database and then load the result into a Pandas DataFrame for visualization or machine learning.

With `jupysql`, you can save query results directly to a Python variable using `<<`.

**Task:** Get total revenue per country and load it into a Pandas DataFrame.

```python
%%sql result_df <<
SELECT 
    c.country, 
    SUM(o.total_amount) as total_revenue
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.country
ORDER BY total_revenue DESC;
```

Now `result_df` is a standard Pandas DataFrame!

```python
# Check the type
print(type(result_df))

# Use Pandas methods
print(result_df.head())

# We can even plot it directly
result_df.plot(kind='bar', x='country', y='total_revenue', title='Revenue by Country');
```

## 4. Pandas to SQL
You can also write a Pandas DataFrame *back* to the database. This is useful for saving cleaned data or model predictions.

```python
# Create a sample DataFrame
data = {'product': ['Widget A', 'Widget B'], 'price': [10.50, 20.00]}
products_df = pd.DataFrame(data)

# DuckDB can query Pandas DataFrames directly!
```

```python
%%sql
SELECT * FROM products_df;
```

## 5. Exercises

### Exercise 1
Write a query to find the top 5 customers by spending, save it to a variable called `top_customers`, and then display the DataFrame.

```python
%%sql
-- Your code here

```

### Exercise 2
Using the `top_customers` DataFrame from Exercise 1, create a simple bar chart of their spending (if you are comfortable with plotting, otherwise just print the descriptive statistics using `.describe()`).

```python
# Your Python code here
```

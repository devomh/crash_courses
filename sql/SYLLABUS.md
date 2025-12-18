# SQL for Data Science: Crash Course Syllabus

This course is designed to take you from basic data retrieval to advanced analytical techniques used by data scientists every day.

## Module 1: The Foundation (Retrieval & Filtering)
*   **The SELECT Statement:** Selecting columns, distinct values, and aliasing.
*   **Filtering:** `WHERE` clauses, logical operators (`AND`, `OR`, `NOT`), `BETWEEN`, `IN`, and `LIKE` (pattern matching).
*   **Sorting & Limiting:** `ORDER BY` and `LIMIT`.
*   **Handling Nulls:** Understanding `NULL`, `IS NULL`, and `COALESCE`.

## Module 2: Aggregation & Grouping (Summarizing Data)
*   **Aggregate Functions:** `COUNT`, `SUM`, `AVG`, `MIN`, `MAX`.
*   **Grouping:** The `GROUP BY` clause.
*   **Filtering Aggregates:** The `HAVING` clause vs. `WHERE`.
*   **Date/Time Aggregation:** Truncating dates to aggregate by month/year (essential for time-series analysis).

## Module 3: Relational Power (Joins)
*   **Types of Joins:** `INNER JOIN`, `LEFT JOIN`, `RIGHT JOIN`, `FULL OUTER JOIN`.
*   **Self Joins:** Joining a table to itself (useful for hierarchical data or comparing rows).
*   **Set Operations:** `UNION` and `UNION ALL`.

## Module 4: Advanced Analysis
*   **CASE Statements:** Creating conditional logic (e.g., binning continuous variables into categories).
*   **Subqueries:** Nested queries in `WHERE`, `FROM`, and `SELECT` clauses.
*   **Common Table Expressions (CTEs):** Using `WITH` clauses to simplify complex logic and improve readability.

## Module 5: Window Functions (Analytical Powerhouse)
*   **Ranking:** `RANK()`, `DENSE_RANK()`, `ROW_NUMBER()`.
*   **Aggregations over Windows:** Running totals and moving averages using `OVER (PARTITION BY ... ORDER BY ...)`.
*   **Offset Functions:** `LEAD()` and `LAG()` (calculating period-over-period growth or churn).

## Module 6: Data Cleaning & Manipulation
*   **String Manipulation:** `CONCAT`, `SUBSTRING`, `TRIM`, `REPLACE`.
*   **Casting:** Converting data types using `CAST` or `::`.
*   **Date/Time Functions:** `DATE_DIFF`, `NOW()`, and extracting parts of dates.

## Module 7: Performance & Integration
*   **Query Optimization:** Basic understanding of execution order and indexing.
*   **Python Integration:** Connecting to SQL databases and pulling results into Pandas DataFrames.

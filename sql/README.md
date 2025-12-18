# SQL for Data Science: Crash Course

Welcome to the **SQL for Data Science Crash Course**. This repository contains a hands-on, fast-paced curriculum designed to take you from basic data retrieval to advanced analytical techniques used by data scientists every day.

## 🎯 Goal
To provide a friction-less environment for learning SQL with a focus on **analysis** rather than database administration. We skip the heavy installation of servers (like PostgreSQL or MySQL) and use **DuckDB**, an in-process analytical database that runs fast and works seamlessly with Python.

## 🛠️ Technology Stack
*   **Database:** [DuckDB](https://duckdb.org/) (Fast, analytical, runs in-memory).
*   **Interface:** Jupyter Notebooks (via [JupySQL](https://jupysql.ploomber.io/)).
*   **Format:** Markdown files (`.md`) that can be converted to Notebooks (`.ipynb`) using [Jupytext](https://jupytext.readthedocs.io/).

## 📂 Course Structure
The course is divided into 7 modules:

1.  **[01_foundation.md](01_foundation.md)**: Retrieval (SELECT), Filtering (WHERE), and Sorting.
2.  **[02_aggregation.md](02_aggregation.md)**: Summarizing data (COUNT, SUM, GROUP BY).
3.  **[03_joins.md](03_joins.md)**: Combining tables (INNER JOIN, LEFT JOIN).
4.  **[04_advanced_analysis.md](04_advanced_analysis.md)**: Logic (CASE), Subqueries, and CTEs.
5.  **[05_window_functions.md](05_window_functions.md)**: Advanced analytics (RANK, LEAD, LAG).
6.  **[06_data_cleaning.md](06_data_cleaning.md)**: String manipulation, Date functions, and Casting.
7.  **[07_performance_integration.md](07_performance_integration.md)**: Query optimization and Pandas integration.

## 🚀 How to Use This Course

### Option 1: Google Colab (Recommended for Quick Start)
1.  Download the `.md` file for the module you want to study.
2.  Download the `data.sql` file.
3.  Go to [Google Colab](https://colab.research.google.com/).
4.  Upload the `.md` file (Colab will automatically treat it as a notebook).
5.  In the Colab file browser (sidebar), upload the `data.sql` file.
6.  Run the cells!

### Option 2: Local Jupyter Environment
1.  Clone this repository.
2.  Install the requirements:
    ```bash
    pip install notebook jupytext duckdb-engine jupysql pandas
    ```
3.  Open the `.md` files in Jupyter Lab or Notebook. Jupytext will render them as runnable notebooks.
    *   *Alternatively, convert them manually:*
        ```bash
        jupytext --to notebook 01_foundation.md
        ```

## 📊 The Data
We use a lightweight, self-contained toy dataset representing a generic **E-commerce** platform.
*   **`customers`**: 20 rows (Names, emails, locations).
*   **`orders`**: 30 rows (Amounts, dates, statuses).

The database is re-created in-memory at the start of every notebook using the `data.sql` script.

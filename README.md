# MySQL: From Fundamentals to Advanced Data Analytics

## Project Overview and Objectives

This repository documents an end-to-end MySQL 8.0+ learning and analytics portfolio structured around two complementary tracks:

1. **Core SQL Curriculum (`Key_SQL_Concepts/`)**: Sixteen progressive SQL scripts built on a custom synthetic workforce database (`workforce_sql_lab`). The scripts cover foundational querying, relational joins, string manipulation, conditional logic, window functions, common table expressions (CTEs), stored procedures, temporary tables, triggers, and scheduled events.
2. **Real-World Data Cleaning and Exploratory Data Analysis (`Data_Cleaning_And_EDA/`)**: This section focuses on cleaning and analyzing a real-world dataset containing 61,431 US Worker Adjustment and Retraining Notification (WARN) Act notices. The workflow includes identifying missing values, validating data formats, detecting duplicates using SHA-256 hashing, standardizing text and categories, and converting data into appropriate data types while preserving the original dataset. The cleaned data is stored in `warn_notices_cleaned` and used for exploratory data analysis, including workforce reduction trends, geographic distributions, company rankings, notice periods, and data quality assessments.

   **Original Dataset Link:** [US WARN Act Layoff Notices – WARN Feed](https://github.com/APVentureEngine/warn-act-notices)

**Core Objectives**
- Demonstrate clean, reproducible MySQL 8.0+ SQL compliant with strict grouping, explicit tie-breaking, and non-destructive staging workflows.
- Model realistic relational edge cases (self-referencing hierarchies, vacant departments, unallocated compensation, salary ties, and zero-bonus rows) in a compact synthetic schema.
- Apply production-style data cleaning, regex validation, hash-based deduplication, and quality auditing to a multi-decade public layoff notice dataset before conducting exploratory analysis.

---

## Repository Structure

```text
MySQL-Data-Analytics/
├── Data_Cleaning_And_EDA/
│   ├── 01.Data_Cleaning.sql                 # Two-part raw ingestion, profiling, deduplication, and cleaning pipeline
│   ├── 02.Exploratory_Data_Analysis.sql     # 14 analytical SQL queries on warn_notices_cleaned
│   ├── warn_notices.csv                     # Raw US WARN notices snapshot (61,431 rows, 11 columns)
│   └── warn_notices_cleaned.csv             # Exported cleaned dataset (61,431 rows, 17 columns)
├── Key_SQL_Concepts/
│   ├── 01.Beginner - Workforce_Create_db.sql
│   ├── 02.Select_Statements.sql
│   ├── 03.Where_Clause.sql
│   ├── 04.Group_BY_and_Order_BY.sql
│   ├── 05.Having_and_Where.sql
│   ├── 06.Limit_and_Aliasing.sql
│   ├── 07.Joins.sql
│   ├── 08.Unions.sql
│   ├── 09.String_Functions.sql
│   ├── 10.Case_Statements.sql
│   ├── 11.Subqueries.sql
│   ├── 12.Window_Functions.sql
│   ├── 13.CTEs.sql
│   ├── 14.Stored_Procedures.sql
│   ├── 15.Temporary_Tables.sql
│   └── 16.Triggers_and_Events.sql
└── README.md
```
---

## SQL Concepts Covered

The `Key_SQL_Concepts/` scripts progress sequentially from schema definition to database automation.

| Level | Script | Primary Concepts and Clauses |
| :--- | :--- | :--- |
| **Fundamental** | `01.Beginner - Workforce_Create_db.sql` | `CREATE DATABASE`, `CREATE TABLE`, `InnoDB`, `PRIMARY KEY`, `FOREIGN KEY` (including self-reference), `UNIQUE`, `CHECK`, `AUTO_INCREMENT`, `DECIMAL` |
| **Fundamental** | `02.Select_Statements.sql` | `SELECT *`, column projection, arithmetic expressions, `ROUND()`, column aliases (`AS`), `SELECT DISTINCT` |
| **Fundamental** | `03.Where_Clause.sql` | Comparison operators (`=`, `>=`, `<`, `<>`), boolean logic (`AND`, `OR`, `NOT`), `LIKE` wildcards (`%`, `_`), date range filtering, `IS NULL` |
| **Fundamental** | `04.Group_BY_and_Order_BY.sql` | `GROUP BY` (`ONLY_FULL_GROUP_BY` compliant), `COUNT`, `AVG`, `MIN`, `MAX`, `SUM`, multi-key `ORDER BY` (`ASC`/`DESC`), tie-breaking with unique IDs |
| **Fundamental** | `05.Having_and_Where.sql` | Pre-aggregation row filtering (`WHERE`) combined with post-aggregation group filtering (`HAVING`) |
| **Fundamental** | `06.Limit_and_Aliasing.sql` | Top-N queries with `LIMIT`, pagination (`LIMIT offset, count` and `LIMIT ... OFFSET ...`), table and column aliasing |
| **Intermediate** | `07.Joins.sql` | `INNER JOIN`, `LEFT OUTER JOIN`, `RIGHT OUTER JOIN`, anti-joins (`WHERE ... IS NULL`), `SELF JOIN` (manager hierarchy), three-table joins |
| **Intermediate** | `08.Unions.sql` | `UNION DISTINCT`, `UNION`, `UNION ALL`, combining labeled review cohorts across tables |
| **Intermediate** | `09.String_Functions.sql` | `LENGTH()`, `CHAR_LENGTH()`, `UPPER()`, `LOWER()`, `TRIM()`, `LTRIM()`, `RTRIM()`, `LEFT()`, `RIGHT()`, `SUBSTRING()`, `CAST()`, `REPLACE()`, `LOCATE()`, `CONCAT()` |
| **Intermediate** | `10.Case_Statements.sql` | Searched `CASE WHEN ... THEN ... ELSE ... END` for pay banding, conditional raise modeling, and `NULL` status classification |
| **Intermediate** | `11.Subqueries.sql` | `IN` subqueries with joins, scalar subqueries in `SELECT` and `WHERE`, derived tables in `FROM`, correlated `EXISTS` |
| **Advanced** | `12.Window_Functions.sql` | `OVER (PARTITION BY ...)`, running totals (`ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW`), `ROW_NUMBER()`, `RANK()`, `DENSE_RANK()` |
| **Advanced** | `13.CTEs.sql` | Single CTEs, multi-CTE queries, explicit CTE column lists, chained CTEs with window ranking |
| **Advanced** | `14.Stored_Procedures.sql` | `CREATE PROCEDURE`, `DELIMITER`, `IN` parameters, multi-result-set procedures, input validation with `SIGNAL SQLSTATE '45000'` |
| **Advanced** | `15.Temporary_Tables.sql` | Session-scoped `CREATE TEMPORARY TABLE`, `CREATE TEMPORARY TABLE ... AS SELECT`, explicit cleanup |
| **Advanced** | `16.Triggers_and_Events.sql` | `AFTER INSERT` triggers, transaction testing with `START TRANSACTION` / `ROLLBACK`, `CREATE EVENT` (`DISABLE` opt-in), `SHOW EVENTS` |

---

## Conclusion

This project brings together foundational MySQL querying, relational modeling, database automation, and real-world data engineering in a single reproducible SQL portfolio. By pairing controlled edge-case testing in `workforce_sql_lab` with a transparent, non-destructive cleaning and EDA pipeline on 61,431 US WARN notices, the repository demonstrates how SQL alone can handle end-to-end ingestion validation, deduplication, quality auditing, and analytical reporting.

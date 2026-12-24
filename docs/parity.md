# SQL Server artifacts and the DuckDB reference run

## What is the deliverable

The SQL Server 2022 scripts under `sql/` are the artifact: DDL, `BULK INSERT` load, the star-schema
ETL, the data-quality controls and the analysis queries. They are written for SQL Server and use
T-SQL: `IDENTITY` surrogate keys, `DATETIME2`, `BIT`, `BULK INSERT`, `PERCENTILE_CONT ... WITHIN GROUP`,
`DATEDIFF` and `DATEADD`.

## Why there is a second engine

The project has to be reproducible and its numbers verifiable without a SQL Server licence, and the
figures have to come from real query results rather than a mock-up. So `run/` executes the *same SQL
text* on DuckDB:

| Step | SQL Server | DuckDB reference run |
|---|---|---|
| DDL | `sql/04_warehouse_ddl.sql` as written | `run/kit.py` translates types (`NVARCHAR`->`VARCHAR`, `DATETIME2`->`TIMESTAMP`, `BIT`->`BOOLEAN`), replaces `IDENTITY(1,1)` with a shared sequence default, and turns `IF OBJECT_ID ... DROP TABLE` guards into `DROP TABLE IF EXISTS` |
| Load | `sql/03_load_staging.sql` (`BULK INSERT`) | `run/build_model.py` reads each CSV with `read_csv` and casts to the staging DDL types. **This is the only step with no T-SQL equivalent.** |
| ETL | `sql/05_etl_warehouse.sql` | executed verbatim through `run/tsql2duck.py` |
| Controls | `sql/06_dq_checks.sql` | executed verbatim |
| Analysis | `sql/analysis/*.sql` | executed verbatim |
| Indexes / FKs | `sql/04b_indexes.sql` | skipped: secondary indexes are not needed at this data volume in DuckDB |

## Translation rules (`run/tsql2duck.py`)

1. `GO` batch separators and `USE <db>` lines are dropped.
2. `DATEDIFF(unit, start, end)` -> `date_diff('unit', start, end)`.
3. `DATEADD(unit, n, base)` -> `(base + (n) * INTERVAL 1 unit)`.
4. `DATETRUNC(unit, x)` -> `date_trunc('unit', x)`.
5. `PERCENTILE_CONT(p) WITHIN GROUP (ORDER BY x) OVER (PARTITION BY g)` -> `quantile_cont(x, p) OVER (PARTITION BY g)`.
6. `ISNULL(a,b)` -> `COALESCE(a,b)`; `LEN` -> `LENGTH`; `STDEV` -> `STDDEV`; `GETDATE()` -> `CURRENT_DATE`.
7. `NVARCHAR(n)`, `VARCHAR(n)`, `CHAR(n)` -> `VARCHAR`.
8. `[identifier]` brackets are removed.

## What could still differ

- **Integer division.** T-SQL truncates `int / int`; DuckDB returns a double. Every ratio in the
  analysis casts its numerator to `DECIMAL` first, so the two engines agree. This is the one rule the
  SQL must obey to stay portable.
- **`PERCENTILE_CONT` interpolation.** Both engines interpolate linearly; with integer day counts the
  values can differ in the last decimal. Figures use the DuckDB output.
- **Collation.** T-SQL string comparison is case-insensitive under the default collation; DuckDB is
  case-sensitive for `GROUP BY` on text. Category names in this dataset are consistently lowercase, so
  no group changes; a future dataset with mixed case would need `LOWER()`.
- **Floating point in distance.** Haversine is computed in `FLOAT` in both; results are rounded to two
  decimals on insert, so band assignment is stable.

## How to check parity yourself

On a SQL Server instance, run `sql/06_dq_checks.sql` and compare with `out/06_dq_checks.csv`; the
row counts, the WARN values and the FAIL count should match line for line. The same holds for
`out/01_monthly_delivery_performance.csv` and the other result sets.

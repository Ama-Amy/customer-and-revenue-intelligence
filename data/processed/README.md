# Processed Data

   CSV results exported from the SQL queries and the notebook. These are the files the Excel workbook and Power BI report read.
   
| File | Source | Rows |
|---|---|---|
| `monthly_revenue_by_store.csv` | `queries/final/01_monthly_revenue_mom.sql` | monthly revenue by store |
| `rank_of_category_revenue.csv` | `queries/final/02_category_rank.sql` | one row per category |
| `v_customer_summary.csv` | view `v_customer_summary` | one row per customer (599) |
| `film_inventory.csv` | `queries/final/03_film_inventory_idle_stock.sql` | one row per copy (4,581) |
| `rfm_segments.csv` | `notebooks/p1_rfm.ipynb` | one row per customer (599) |

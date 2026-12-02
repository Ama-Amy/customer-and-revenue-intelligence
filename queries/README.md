# Queries

Run order (MySQL Workbench, after loading the Sakila database):

1. `transformations/01_create_views.sql` creates the views `v_rental_fact` and `v_customer_summary`.
2. `transformations/02_rental_with_late_flag.sql` builds the rental-level data with the late / punctual flag.
3. `final/` holds the three queries behind the findings: monthly revenue with month-on-month change, category ranking, and film inventory (idle stock).

Results are exported as CSV into `data/processed/`.

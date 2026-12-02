-- Monthly revenue by store, with month-on-month change using LAG()
USE sakila;

WITH monthly AS (
    SELECT
        store_id,
        DATE_FORMAT(rental_date, '%Y-%m') AS rental_month,
        SUM(amount)                       AS revenue
    FROM v_rental_fact
    GROUP BY store_id, DATE_FORMAT(rental_date, '%Y-%m')
)
SELECT
    store_id,
    rental_month,
    revenue,
    LAG(revenue) OVER (PARTITION BY store_id ORDER BY rental_month) AS prev_month_revenue,
    revenue - LAG(revenue) OVER (PARTITION BY store_id ORDER BY rental_month) AS mom_change,
    ROUND(100 * (revenue - LAG(revenue) OVER (PARTITION BY store_id ORDER BY rental_month))
              / LAG(revenue) OVER (PARTITION BY store_id ORDER BY rental_month), 1) AS mom_change_pct
FROM monthly
ORDER BY store_id, rental_month;

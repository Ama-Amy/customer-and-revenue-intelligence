-- Categories ranked by revenue and by revenue per rental
USE sakila;

SELECT
    category,
    COUNT(*)                                           AS rentals,
    SUM(amount)                                        AS revenue,
    ROUND(SUM(amount) / COUNT(*), 2)                   AS revenue_per_rental,
    RANK() OVER (ORDER BY SUM(amount) DESC)            AS rank_by_revenue,
    RANK() OVER (ORDER BY SUM(amount) / COUNT(*) DESC) AS rank_by_rev_per_rental
FROM v_rental_fact
GROUP BY category
ORDER BY rank_by_revenue;

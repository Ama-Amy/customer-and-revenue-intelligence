-- Customer Revenue Intelligence (Sakila): reusable views
-- Run after loading the Sakila schema and data into MySQL.
USE sakila;

-- View 1: one row per rental, with payment, film, category, customer and store
CREATE OR REPLACE VIEW v_rental_fact AS
SELECT
    r.rental_id,
    r.rental_date,
    r.return_date,
    p.payment_id,
    p.payment_date,
    COALESCE(p.amount, 0)       AS amount,
    i.inventory_id,
    f.film_id,
    f.title                     AS film_title,
    f.rental_duration,
    f.rental_rate,
    cat.category_id,
    cat.name                    AS category,
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    s.store_id
FROM rental r
LEFT JOIN inventory i      ON i.inventory_id = r.inventory_id
LEFT JOIN film f           ON f.film_id      = i.film_id
LEFT JOIN film_category fc ON fc.film_id     = f.film_id
LEFT JOIN category cat     ON cat.category_id = fc.category_id
LEFT JOIN customer c       ON c.customer_id  = r.customer_id
LEFT JOIN store s          ON s.store_id     = i.store_id
LEFT JOIN payment p        ON p.rental_id    = r.rental_id;

-- View 2: one row per customer (needs v_rental_fact above)
CREATE OR REPLACE VIEW v_customer_summary AS
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.store_id                             AS home_store_id,
    MAX(v.rental_date)                     AS last_rental_date,
    COUNT(v.rental_id)                     AS number_of_rentals,
    COALESCE(SUM(v.amount), 0)             AS total_spend
FROM customer c
LEFT JOIN v_rental_fact v ON v.customer_id = c.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.store_id;

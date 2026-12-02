-- Rental-level dataset with a late / punctual flag (exported as rental_return_duration.csv)
USE sakila;

SELECT
    r.rental_id,
    r.rental_date,
    r.return_date,
    p.payment_id,
    p.payment_date,
    COALESCE(p.amount, 0)            AS amount,
    i.inventory_id,
    f.film_id,
    f.title                          AS film_title,
    f.rental_duration,
    f.rental_rate,
    cat.category_id,
    cat.name                         AS category,
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    s.store_id,
    CASE
        WHEN r.return_date IS NULL THEN NULL
        WHEN r.return_date > r.rental_date + INTERVAL f.rental_duration DAY THEN 'late'
        ELSE 'punctual'
    END                              AS is_late
FROM rental r
LEFT JOIN inventory i      ON i.inventory_id = r.inventory_id
LEFT JOIN film f           ON f.film_id      = i.film_id
LEFT JOIN film_category fc ON fc.film_id     = f.film_id
LEFT JOIN category cat     ON cat.category_id = fc.category_id
LEFT JOIN customer c       ON c.customer_id  = r.customer_id
LEFT JOIN store s          ON s.store_id     = i.store_id
LEFT JOIN payment p        ON p.rental_id    = r.rental_id;

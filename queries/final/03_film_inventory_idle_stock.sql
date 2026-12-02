-- Times each physical copy was rented (finds idle stock)
USE sakila;

SELECT
    i.inventory_id,
    f.title,
    i.store_id,
    COUNT(r.rental_id) AS times_rented
FROM inventory i
JOIN film f            ON f.film_id = i.film_id
LEFT JOIN rental r     ON r.inventory_id = i.inventory_id
GROUP BY i.inventory_id, f.title, i.store_id
ORDER BY times_rented DESC, i.inventory_id ASC;

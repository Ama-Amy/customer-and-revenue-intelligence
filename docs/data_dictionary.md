## Data Dictionary
Every dataset used in this project, with its source, grain (what one row means) and columns. Types are the MySQL types in the Sakila database; CSV exports store them as text or numbers.

## Source: Sakila tables used

| Table | What it holds |
| :--- | :--- |
| `rental` | One row per rental (customer, copy rented, rental and return dates) |
| `payment` | One row per payment, linked to a rental |
| `inventory` | One row per physical copy of a film, held by a store |
| `film` | Film details, including `rental_duration` (days allowed) and `rental_rate` |
| `film_category`, `category` | Link each film to its genre |
| `customer` | One row per customer, with a home store |
| `store` | The two stores |

## `v_rental_fact` (view)

**Grain:** one row per rental (16,044 rows). **Built by:** `queries/transformations/01_create_views.sql`.

| Column | Type | Description | Notes |
| :--- | :--- | :--- | :--- |
| `rental_id` | INT | Unique rental | Primary key of the view |
| `rental_date` | DATETIME | When the film was rented | 2005-05-24 to 2006-02-14 |
| `return_date` | DATETIME | When it came back | NULL for 183 rentals |
| `payment_id` | INT | Payment for the rental | |
| `payment_date` | DATETIME | When the payment was made | |
| `amount` | DECIMAL(5,2) | Payment in US dollars | `0` when no payment; 24 rentals are $0.00 |
| `inventory_id` | INT | The physical copy rented | |
| `film_id` | INT | Film rented | |
| `film_title` | VARCHAR | Film name | |
| `rental_duration` | TINYINT | Days allowed before the film is late | |
| `rental_rate` | DECIMAL(4,2) | Price per rental period | |
| `category_id`, `category` | INT, VARCHAR | Film genre | 16 categories |
| `customer_id`, `customer_name` | INT, VARCHAR | Customer | 599 customers |
| `store_id` | TINYINT | Store holding the copy | 1 or 2 |

## `rental_return_duration` (query result)

**Grain:** one row per rental. **Built by:** `queries/transformations/02_rental_with_late_flag.sql`. Same columns as `v_rental_fact`, plus:

| Column | Type | Description | Notes |
| :--- | :--- | :--- | :--- |
| `is_late` | VARCHAR (derived) | `late`, `punctual`, or NULL if not returned | Late means returned after `rental_date` + `rental_duration` days. 8,121 late, 7,740 punctual, 183 NULL |

## `v_customer_summary` (view)

**Grain:** one row per customer (599 rows). **Built by:** `queries/transformations/01_create_views.sql`.

| Column | Type | Description | Notes |
| :--- | :--- | :--- | :--- |
| `customer_id` | INT | Customer key | |
| `customer_name` | VARCHAR | Full name | |
| `home_store_id` | TINYINT | Customer's home store | |
| `last_rental_date` | DATETIME | Most recent rental | Recency input for RFM |
| `number_of_rentals` | INT | Rentals made | Frequency input for RFM |
| `total_spend` | DECIMAL | Total revenue from the customer | Monetary input for RFM |

## `monthly_revenue_by_store` (query result)

**Grain:** one row per store per month. **Built by:** `queries/final/01_monthly_revenue_mom.sql`.

| Column | Description | Notes |
| :--- | :--- | :--- |
| `store_id` | Store | 1 or 2 |
| `rental_month` | Month, as `YYYY-MM` | |
| `revenue` | Revenue in US dollars | |
| `prev_month_revenue` | Revenue of the previous month for that store | NULL for the first month |
| `mom_change` | Revenue minus previous month | |
| `mom_change_pct` | Month-on-month change in percent | February 2006 is a very small batch, so its change is about -98% |

## `rank_of_category_revenue` (query result)

**Grain:** one row per category. **Built by:** `queries/final/02_category_rank.sql`.

| Column | Description |
| :--- | :--- |
| `category` | Film genre |
| `rentals` | Number of rentals |
| `revenue` | Revenue in US dollars |
| `revenue_per_rental` | Revenue divided by rentals |
| `rank_by_revenue` | Rank by total revenue (1 is highest) |
| `rank_by_rev_per_rental` | Rank by revenue per rental (1 is highest) |

## `film_inventory` (query result)

**Grain:** one row per physical copy (4,581 rows). **Built by:** `queries/final/03_film_inventory_idle_stock.sql`.

| Column | Description | Notes |
| :--- | :--- | :--- |
| `inventory_id` | The copy | |
| `title` | Film name | |
| `store_id` | Store holding the copy | |
| `times_rented` | How many times it was rented | 1 copy was never rented, 4 were rented once |

## `rfm_segments` (notebook output)

**Grain:** one row per customer (599 rows). **Built by:** `notebooks/p1_rfm.ipynb`.

| Column | Description | Notes |
| :--- | :--- | :--- |
| `customer_id` | Customer key | |
| `recency` | Days between the customer's last rental and the snapshot date | Snapshot is 2006-02-15 |
| `frequency` | Number of rentals | |
| `monetary` | Total spend in US dollars | |
| `r_score`, `f_score`, `m_score` | Scores from 1 to 5 (5 is best) | Equal-sized quintiles; recency is reversed so recent scores high |
| `RFM_score` | The three scores joined, for example `545` | |
| `RFM_total` | The three scores added together | 3 to 15 |
| `segment` | Customer segment | Eight segments, for example Champions, At Risk (high value) |
| `top_20pct_customer` | True for the 120 highest spenders | Used for the 26.6% revenue share |

  
  

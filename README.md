# Customer & Revenue Intelligence: Sakila Film Rental Analysis
> *An end-to-end analysis of a two-store film rental business in SQL, Python, Excel and Power BI, answering where revenue comes from, which customers and categories drive it, and where it leaks through idle stock and late returns.*

![Dashboard](visuals/dashboard.png)
---

## ⚙️ Project Type Flags

- [ ] SQL Analysis / Querying
- [ ] Dashboard / Data Visualization
- [ ] Data Pipeline
- [ ] Data Cleaning / Wrangling
- [ ] End-to-End (multiple of the above)
- [ ] Python

---

## Table of Contents
1. Project Overview
2. Objectives
3. Project Scope & Tools
4. Repository Structure
5. Data Workflow
6. Data Model & Schema
7. ERD - Entity Relationship Diagram
8. Analysis & Metrics
9. Key Insights
10. Recommendations
11. Assumptions & Limitations
12. Future Enhancements
13. Deliverables
14. Author

---

## 1. Project Overview


**Context:** A two-store film rental business wanted to understand its revenue: how it moves over time, which film categories earn the most, how much depends on a few customers, which stock is not being used, and how many rentals come back late. The data comes from the Sakila sample database, which holds rentals and payments from May 2005 to February 2006.

**Problem Statement:** The owners had raw operational tables but no single view of revenue and customer behaviour, so they could not tell whether performance was driven by the store, the category, the customer mix or the return policy.

**Approach:** I built reusable SQL views on top of the source tables, answered the five questions with SQL queries, scored customers by recency, frequency and spend (RFM) in Python, cross-checked the totals in Excel, and presented the results in a one-page Power BI dashboard and a one-page memo.

**Outcome:** Revenue is $67,406.56 from 16,044 rentals by 599 customers, shared almost evenly by the two stores. Revenue is spread broadly across customers (the top 20% bring 26.6%), idle stock is negligible, and 51.2% of returned rentals came back late, which is the clearest area to act on.

---

## 2. Objectives


- **Primary Objective:** Quantify where the business's revenue comes from and where it leaks, in a form the owners can act on.
- **Secondary Objective 1:** Determine how revenue moves by month and store, and identify the highest-earning film categories by total revenue and by revenue per rental.
- **Secondary Objective 2:** Measure how concentrated revenue is among customers, using the top-20% share and RFM segments.
- **Secondary Objective 3:** Quantify idle inventory and the late-return rate, and tie three recommendations to those numbers.

> 💡 *Every analysis decision in this project traces back to one of these objectives.*

---

## 3. Project Scope & Tools

### Scope


| Dimension | Details |
|-----------|---------|
| **In Scope** | 	Rentals and payments in the Sakila database for both stores; monthly revenue, category ranking, customer value (top-20% share and RFM), idle inventory and late returns; three recommendations tied to numbers |
| **Out of Scope** | Editing the source tables (all work is in views and queries); forecasting or predictive modelling; any data outside Sakila, such as costs or marketing spend, which the database does not contain |
| **Time Period** | 24 May 2005 to 14 February 2006 (rentals are concentrated in May to August 2005, plus a small batch in February 2006) |
| **Granularity** | One row per rental for revenue and returns; one row per customer for RFM; one row per physical copy for inventory |

### Tools & Technologies


| Category | Tool(s) Used |
|----------|-------------|
| Data Storage | MySQL (Sakila sample database), CSV exports |
| Data Processing | SQL (views, CTEs, window functions), Python |
| Analysis | 	pandas, NumPy, SQLAlchemy, PyMySQL, Excel pivot tables |
| Visualization | Power BI, Matplotlib |
| Version Control | Git / GitHub |
| Documentation | Markdown |
| Other | Jupyter (VS Code) |

---

## 4. Repository Structure

```
customer-and-revenue-intelligence/
│
├── data/
│   ├── raw/                  # Note on where the Sakila source data comes from
│   └── processed/            # CSV exports used by Excel and Power BI
│
├── notebooks/                # p1_rfm.ipynb and p1_rfm.html
│
├── queries/
│   ├── transformations/      # Views and the rental-level query with the late flag
│   └── final/                # The queries behind the findings
│
├── reports/                  # p1_report.pbix, p1_report.pdf, p1_analysis.xlsx
│
├── visuals/                  # Dashboard and screenshots used in this README
│
├── docs/                     # Memo, data dictionary, project notes, references
│
├── project_metadata.yml      # Machine-readable metadata
├── requirements.txt          # Python packages
└── README.md                 # You are here
```

> ⚠️ *Delete folders you didn't use. An empty folder is worse than no folder.*
> SQL-heavy projects: keep `queries/`. Analysis-only projects: keep `notebooks/`. Both? Keep both.

---

## 5. Data Workflow


```
[Sakila MySQL database]
      ↓
[SQL views: v_rental_fact, v_customer_summary]
      ↓
[SQL queries + CSV exports]  →  [Python: RFM scoring]
      ↓
[Excel: control totals and pivots]
      ↓
[Power BI dashboard + one-page memo]
```

1. **Source:** The Sakila sample database in MySQL, loaded locally. It holds 16,044 rentals and 16,044 payments for two stores.
2. **Ingestion:** Views built on top of the source tables, so the source data is never changed. Results are exported to CSV and read by Excel and Power BI. The notebook reads from MySQL, with a CSV option.
3. **Cleaning:** Every rental is kept using `LEFT JOIN`s. Missing payments count as $0 (`COALESCE`); 24 rentals have a $0.00 payment. 183 rentals have no return date, so they are left out of late-return rates. A late flag is added when a film comes back after its allowed rental days.
4. **Transformation:** A customer view with last rental date, number of rentals and total spend; monthly revenue with month-on-month change; category ranking by revenue and by revenue per rental; times each copy was rented; RFM scores and segments.
5. **Analysis:** SQL window functions (`LAG()`, `RANK()`), RFM quintile scoring, top-20% revenue share, and control totals compared between SQL and Excel.
6. **Output:** One-page Power BI dashboard, Excel workbook with three pivot tables, a notebook, and a one-page memo.

**Validation:** 16,044 rentals equals 16,044 payments in the source, and revenue of $67,406.56 matches the payment table total. The Excel control totals match SQL exactly: revenue, 16,044 rentals and 599 customers, each with a difference of 0.

![Excel control totals](visuals/excel_control_totals_reconciliation.png)
---

## 6. Data Model & Schema


### Dataset / Table: v_rental_fact (view)

| Field Name | Data Type | Description | Example Value |
|------------|-----------|-------------|---------------|
| rental_id | INT | Unique rental | 1 |
| rental_date | DATETIME | When the film was rented | 2005-05-24 22:53:30|
| return_date | DATETIME | When it came back; NULL if not returned | 2005-05-26 22:04:30 |
| amount | DECIMAL(5,2) | Payment in US dollars; 0 if none | 2.99 |
| film_title, category | VARCHAR | Film and its genre | Family |
| rental_duration | TINYINT | Days allowed before the film is late | 7 |
| customer_id | INT | Customer | 130 |
| store_id | TINYINT | Store holding the copy | 1 |

> **Row count:** 16,044 rows (one per rental)
> **Date range:** 2005-05-24 – 2006-02-14
> **Key join / relationship:** rental.inventory_id → inventory.inventory_id, payment.rental_id → rental.rental_id

### Dataset / Table: v_customer_summary (view)

| Field Name | Data Type | Description | Example Value |
|------------|-----------|-------------|---------------|
|customer_id | INT | Customer key | 1 |
| last_rental_date | DATETIME | Most recent rental (Recency) | 2005-08-22 20:03:46|
| number_of_rentals | INT |Rentals made (Frequency) | 32 |
| total_spend | DECIMAL | Total revenue from the customer (Monetary) | 118.68|

> **Row count:** 599 rows (one per customer)

### Dataset / Table: rfm_segments (notebook output)

| Field Name | Data Type | Description | Example Value |
|------------|-----------|-------------|---------------|
|customer_id | INT | Customer key | 1 |
| r_score, f_score, m_score | INT | Score from 1 to 5, where 5 is best | 1, 5, 4|
| RFM_total | INT | The three scores added together | 10 |
| segment | VARCHAR | 	Customer segment (eight segments) | At Risk (high value) |
| top_20pct_customer | 	BOOLEAN | True for the 120 highest spenders | False |

> **Row count:** 599 rows
The rental-level query with the is_late flag (late, punctual, or NULL) is described in the data dictionary.
---

## 7. ERD - Entity Relationship Diagram
### The tables from the Sakila database that the views are built on:


```mermaid
erDiagram
    CUSTOMER {
        int customer_id PK
        int store_id FK
        string first_name
        string last_name
    }
    STORE {
        int store_id PK
    }
    RENTAL {
        int rental_id PK
        int inventory_id FK
        int customer_id FK
        datetime rental_date
        datetime return_date
    }
    PAYMENT {
        int payment_id PK
        int rental_id FK
        int customer_id FK
        decimal amount
    }
    INVENTORY {
        int inventory_id PK
        int film_id FK
        int store_id FK
    }
    FILM {
        int film_id PK
        string title
        int rental_duration
        decimal rental_rate
    }
    FILM_CATEGORY {
        int film_id PK, FK
        int category_id PK, FK
    }
    CATEGORY {
        int category_id PK
        string name
    }
    CUSTOMER ||--o{ RENTAL : places
    RENTAL ||--o| PAYMENT : "paid by"
    INVENTORY ||--o{ RENTAL : "rented as"
    FILM ||--o{ INVENTORY : "stocked as"
    STORE ||--o{ INVENTORY : holds
    STORE ||--o{ CUSTOMER : "home of"
    FILM ||--o{ FILM_CATEGORY : "tagged in"
    CATEGORY ||--o{ FILM_CATEGORY : groups
```
---

**Table Relationships Summary:**

| Relationship | Join Key | Type |
|-------------|----------|------|
| `rental` → `customer` | `customer_id` | Many-to-One |
| `rental` → `inventory` | `inventory_id` | Many-to-One |
| `payment` → `rental` | `rental_id` | One-to-One |
| `inventory` → `film`, `store` | `film_id`, `store_id` | Many-to-One |
| `film_category` → `film`, `category` | `film_id`, `category_id` | Many-to-One |

---

## 8. Analysis & Metrics


### Analytical Approach

The work answers five set questions, so it is a descriptive analysis rather than a hypothesis test. Each question has a SQL query or notebook step, and the results are cross-checked in Excel and shown in Power BI. The statistical content is descriptive (totals, rates, ranks and shares), with RFM scoring used to segment customers.

### Key Metrics Defined

| Metric | Plain-Language Definition | Why It Matters |
|--------|--------------------------|----------------|
| Revenue | Sum of payment amounts in US dollars | The anchor figure all other metrics are checked against |
| Revenue per rental | Revenue divided by number of rentals, by category | Separates categories that earn through volume from those that earn per rental |
| Month-on-month change | Percentage change in a store's monthly revenue versus the previous month | Shows seasonality and peaks |
| Top-20% revenue share | Share of revenue from the 20% highest-spending customers | Tests whether the business depends on a few big spenders |
| RFM segment | Customer group from Recency, Frequency and Monetary scores (1 to 5) | Finds customers worth rewarding or winning back |
| Late-return rate | Rentals returned after rental date plus allowed days, divided by rentals with a return date | Measures whether the return policy works |
| Times rented | Number of rentals per physical copy | Finds idle stock |


### Methods Used

- Trend analysis of monthly revenue by store, with SQL `LAG()` for month-on-month change.
- Category ranking with SQL `RANK()` by revenue and by revenue per rental.
- Customer concentration with a cumulative revenue curve and the top-20% share.
- RFM scoring in Python using equal-sized quintiles (recency reversed so recent scores high), then rule-based segments.
- Control totals compared between SQL and Excel, with three Excel pivot tables (month × store, revenue per customer, revenue by category).

![Excel pivot tables](visuals/excel_category_revenue.png)                        ![Excel pivot tables](visuals/excel_monthly_revenue_by_store.png)

---

## 9. Key Insights

**Insight 1: Both stores perform almost identically, and the pattern is seasonal, not store-specific.**
Store 1 earned $33,679.79 and store 2 $33,726.77. Both peaked in July 2005 ($14,308.66 and $14,060.25) and fell in August (-16.6% and -13.7%). February 2006 is a tiny batch ($243.10 and $271.08), so its -98% change is a data artefact. Timing matters more than which store.

![Monthly revenue by store](visuals/sql_monthly_revenue.png)

**Insight 2: Revenue rank and revenue per rental tell different stories.**
Sports leads on revenue ($5,314.21 from 1,179 rentals) but is third per rental ($4.51). Comedy is first per rental ($4.66) but fifth on revenue. Animation is third on revenue but 12th per rental ($3.99), and Action is 13th per rental ($3.94). Some categories earn mainly through volume, so promotion could shift toward the higher-yield ones.

![Category ranking](visuals/sql_category_rank.png)

**Insight 3: Revenue is spread broadly across customers, and a high-value group is slipping away.**
The top 20% of customers (120 of 599) bring $17,951.35, or 26.6% of revenue, and the biggest single customer spent $221.55. By RFM segment, Champions (111 customers) bring 21.9% of revenue, and "At Risk (high value)" customers (86) bring another 17.1%. The business does not depend on a few big spenders, but the at-risk group is worth winning back.

![Revenue concentration curve](visuals/top20_revenue_curve.png)

![RFM segments](visuals/rfm_segments_chart.png)

**Insight 4: Idle stock is not a problem.**
Of 4,581 copies, 1 was never rented and 4 were rented once. Almost every copy was rented 2 to 5 times, so there is little stock to clear.

**Insight 5: Late returns are the clearest leak, and they are a policy issue rather than a store issue.**
51.2% of returned rentals were late (8,121 of 15,861). It barely differs by store (51.6% vs 50.8%) but varies by category, from 55.7% for Sports to 42.7% for Travel. Because both stores behave the same, the rental period or late fee is the place to look.

---

## 10. Recommendations

| Priority | Recommendation | Based On | Suggested Owner |
|----------|---------------|----------|-----------------|
| High | Review the rental period and late fee, starting with Sports, Comedy and New (55 to 56% late), since over half of returns are late | Insight 5 | Store operations / management |
| Medium | Run a win-back offer for the 86 "At Risk (high value)" customers, who bring 17.1% of revenue, alongside a broad loyalty offer | Insight 3 | Marketing / store managers |
| Low | Shift promotion toward high-yield categories: Comedy ($4.66 per rental) and New ($4.63) over Animation ($3.99) and Action ($3.94) | Insight 2 | Merchandising / purchasing |
---

## 11. Assumptions & Limitations

### Assumptions
- Revenue is the payment amount in US dollars.
- A rental is late when it is returned after the rental date plus the film's allowed days (`rental_duration`).
- RFM recency is measured from 15 February 2006, one day after the last rental in the data.
- The Sakila data is accepted as complete; 16,044 rentals match 16,044 payments.

### Limitations
- Sakila is a sample database, so results describe this dataset, not a real business.
- The data covers May to August 2005 plus a small batch in February 2006, so trends beyond summer 2005 cannot be read from it.
- 183 rentals have no return date and are left out of late-return rates.
- Recency is lumpy: most customers last rented in August 2005 or in the February 2006 batch (median 176 days), so the recency score separates two groups more than it ranks a gradual range.
- The database has no cost or margin data, so profitability cannot be measured.
- Segment results depend on the quintile cut-offs and rules chosen.

> *The goal here is pre-emptive Q&A. What would a thoughtful skeptic push back on? Document the answer here, before they ask.*

---

## 12. Future Enhancements

- [ ] Add a revenue forecast by store and category.
- [ ] Test the late-return findings against late-fee income to see whether late returns earn or cost money.
- [ ] Compare RFM segments against actual repeat behaviour.
- [ ] Connect the dashboard to a live database instead of CSV exports.
---

## 13. Deliverables

| Deliverable | Description | Location |
|-------------|-------------|----------|
| Memo | One-page summary with answers and recommendations | [`docs/p1_memo.pdf`](docs/p1_memo.pdf) |
| Data dictionary | Every dataset, with source, grain and columns | [`docs/data_dictionary.md`](docs/data_dictionary.md) |
| Project notes | Decisions made, problems found and fixes | [`docs/project_notes.md`](docs/project_notes.md) |
| SQL queries | Views and the queries behind the findings | [`queries/`](queries/) |
| Notebook | RFM scoring, segments and the top-20% share | [`notebooks/p1_rfm.ipynb`](notebooks/p1_rfm.ipynb) |
| Excel workbook | Control totals and three pivot tables | [`reports/p1_analysis.xlsx`](reports/p1_analysis.xlsx) |
| Power BI report | One-page dashboard (and PDF export) | [`reports/p1_report.pbix`](reports/p1_report.pbix) |
| Processed data | CSV exports, including `rfm_segments.csv` | [`data/processed/`](data/processed/) |


---

## 14. Author

**Chiamaka Ijezie**
Data Analyst

- 🔗 [[LinkedIn](https://www.linkedin.com/in/chiamaka-vanessa-ijezie-techieuj/)]
- 💼 [[GitHub profile](https://github.com/Ama-Amy))]
- 📧 [[Email](vanessaijezie@gmail.com)]

---

*Last updated: December 2026*
*If this template helped you, consider starring the repository.*

  # Project Notes 
  
  Decisions made, problems found and how each was handled. Useful for anyone who needs to understand why the numbers look the way they do.
  
  ## The task
  
  A two-store film rental business wanted five questions answered, with three recommendations tied to numbers: revenue trend by month and store; which categories earn the most; how concentrated revenue is among customers; which stock sits idle; how many rentals come back late. The work is in SQL, Python, Excel and Power BI, with a one-page memo for the client.
  
  ## Decisions
  
  | Topic | Decision | Reason |
  | :--- | :--- | :--- |
  | Source tables | Not changed; all work is in views and queries | Keeps the source data safe and the work repeatable |
  | Joins | `LEFT JOIN` from `rental` | Keeps every rental even if a related row is missing |
  | Missing payments | Counted as $0 with `COALESCE` | Stops missing values breaking totals |
  | Late rentals | Late when returned after rental date + the film's `rental_duration` days | Matches how the rental period is defined in Sakila |
  | Rentals with no return date (183) | Left out of late-return rates | Whether they are late is unknown |
  | RFM snapshot date | 2006-02-15, one day after the last rental | The data is from 2005 and 2006, so today's date would make every customer look inactive |
  | RFM scoring | Equal-sized quintiles using `qcut` on `rank(method="first")` | Many customers tie on recency and frequency, and this method still gives five equal groups |
  | Power BI data | Read the CSV exports, not a live database connection | Keeps the report easy to open on any computer |
  | Database password | Entered at run time with `getpass`, never saved in the notebook | Keeps credentials out of the repository |
  
  ## Problems found and fixes
  
  1. **February 2006 is a tiny batch.** Only $243.10 (store 1) and $271.08 (store 2) of revenue, so month-on-month change for that month is about -98%. Treated as a data artefact and not as a business drop.
  2. **Notebook outputs disagreed.** An early scoring method (percentile bins) gave six segments with Champions at 141, while the exported file used the equal-sized quintile method (eight segments, Champions 111). The notebook was changed to the quintile method and run again from the top so the notebook, the CSV and the write-up agree.
  3. **Missing column error in the RFM export.** The customer table was built without `customer_id`, so the export step failed. Adding the column when the table is built fixed it.
  4. **Recency is lumpy.** Most customers last rented in August 2005 or in the February 2006 batch (median 176 days), so the recency score separates two groups more than it ranks a smooth range.
  5. **Late-return rate is high.** 51.2% of returned rentals are late (8,121 of 15,861). This is a feature of the sample data, so it is reported but read with care.
  
  ## Checks that passed
  
  - 16,044 rentals in `v_rental_fact` equals 16,044 payments in the source table.
  - Revenue of $67,406.56 matches the payment table total.
  - 599 customers in SQL, Python, Excel and Power BI.
  - The Excel control totals match SQL with a difference of 0.
  
  ## Open items and ideas
  
  - Add a revenue forecast.
  - Test the late-return findings against late-fee income.
  - Compare RFM segments against real repeat behaviour.
  - Add a live database connection to the dashboard.
  
      

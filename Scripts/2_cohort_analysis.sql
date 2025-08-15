-- name: days_since_first_purchase --
WITH purchase_days AS (
  SELECT
    customerkey,
    total_net_revenue,
    orderdate - MIN(orderdate) OVER (PARTITION BY customerkey) AS days_since_first_purchase
  FROM cohort_analysis ca
),
daily AS (
  SELECT
    days_since_first_purchase,
    SUM(total_net_revenue) AS total_revenue
  FROM purchase_days
  GROUP BY days_since_first_purchase
),
daily_with_total AS (
  SELECT
    days_since_first_purchase,
    total_revenue,
    SUM(SUM(total_revenue)) OVER () AS grand_total
  FROM daily
  GROUP BY days_since_first_purchase, total_revenue
)
SELECT
  days_since_first_purchase,
  total_revenue,
  100.0 * total_revenue / grand_total AS percentage_of_total_revenue,
  SUM(100.0 * total_revenue / grand_total) OVER (
    ORDER BY days_since_first_purchase
    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
  ) AS cumulative_percentage_of_total_revenue
FROM daily_with_total
ORDER BY days_since_first_purchase;

-- name: cohort_income --
SELECT
	ca.cohort_year,
	ROUND(SUM(ca.total_net_revenue)) AS total_revenue,
	COUNT(DISTINCT customerkey) AS total_customers,
	ROUND(SUM(ca.total_net_revenue) / COUNT(DISTINCT customerkey)) AS customer_revenue_per_year
FROM
	cohort_analysis ca
WHERE
	ca.orderdate = ca.first_purchase_date
GROUP BY
	ca.cohort_year;
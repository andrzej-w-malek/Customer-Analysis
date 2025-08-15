WITH last_purchase AS (
	SELECT
			MAX(cohort_year) AS cohort_year,
			customerkey,
			MAX(first_purchase_date),
			MAX(client_name) AS client_name,
			MAX(orderdate) AS last_purchase_date
	FROM
			cohort_analysis
	WHERE
			first_purchase_date < (
			SELECT
					MAX(first_purchase_date)
			FROM
					cohort_analysis
		)::DATE - INTERVAL '6 months'
	GROUP BY
			customerkey
),
	churned_customers AS(
	SELECT
		cohort_year,
		customerkey,
		client_name,
		last_purchase_date,
		CASE
			WHEN last_purchase_date >= (SELECT MAX(first_purchase_date) FROM cohort_analysis)::DATE - INTERVAL '6 months' THEN 'Active'
			ELSE 'Churned'
		END AS churned_status
	FROM
		last_purchase
	)
	SELECT 
		cohort_year,
		churned_status,
		COUNT(customerkey) AS num_customers,
		ROUND(100 * COUNT(customerkey) / SUM(COUNT(customerkey)) OVER (PARTITION BY cohort_year), 2) AS percentage_of_all_customers
FROM
		churned_customers
GROUP BY
		churned_status,
		cohort_year
ORDER BY
	cohort_year,
	churned_status
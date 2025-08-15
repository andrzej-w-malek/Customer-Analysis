WITH customer_ltv AS (
	SELECT
		customerkey,
		SUM(total_net_revenue) AS customer_ltv
	FROM
		cohort_analysis ca
	GROUP BY
		ca.customerkey
),
percentiles AS (
	SELECT
		PERCENTILE_CONT(0.25) WITHIN GROUP (
		ORDER BY
			customer_ltv
		) AS p25,
		PERCENTILE_CONT(0.75) WITHIN GROUP (
		ORDER BY
			customer_ltv
		) AS p75
	FROM
		customer_ltv
),
customer_ltv_classes AS(
SELECT
    cl.customer_ltv,
    CASE
        WHEN cl.customer_ltv < p.p25 THEN 'Low Value'
        WHEN cl.customer_ltv > p.p75 THEN 'High Value'
        ELSE 'Medium Value'
    END AS ltv_class
FROM percentiles p CROSS JOIN customer_ltv cl
)
SELECT 
	ltv_class,
	SUM(customer_ltv)
FROM
	customer_ltv_classes
GROUP BY
	ltv_class
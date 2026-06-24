-- Module 2: Profit Bleeding (Where are we Losing money?)

-- The discount trap
SELECT category, sub_category,
	   Round(SUM(Sales),2) AS total_sales,
	   ROUND(AVG(discount)*100,2) as avg_discount_pct,
	   ROUND(SUM(profit),2) AS total_profit
FROM sales
GROUP BY category, sub_category
ORDER BY total_profit ASC;


-- The Return Problem
SELECT
    region,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN returned = 'Yes' THEN 1 ELSE 0 END) AS returned_orders,
    ROUND(SUM(CASE WHEN returned = 'Yes' THEN 1 ELSE 0 END)::numeric / COUNT(*) * 100,2) AS return_rate_pct
FROM sales
GROUP BY region
ORDER BY return_rate_pct DESC;



-- Top 10 loss-making customers
SELECT customer_id, customer_name,
		ROUND(SUM(sales),2) AS total_sales,
		ROUND(SUM(profit),2) AS total_loss
FROM sales
GROUP BY customer_id, customer_name
HAVING SUM(profit) < 0
ORDER BY total_loss
LIMIT 10;


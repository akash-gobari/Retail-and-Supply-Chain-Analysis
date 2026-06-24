-- MODULE 3- Supply Chain and Logistics

-- Shipping Delay Analysis
SELECT
    ship_mode,
    ROUND(AVG(shipdate - orderdate), 2) AS avg_shipping_days
FROM sales
GROUP BY ship_mode
ORDER BY avg_shipping_days;



-- Late delivery Impact
WITH shippingdata AS (
    SELECT
        order_id,
        returned,
        shipdate - orderdate AS delivery_days
    FROM sales
)

SELECT
    CASE
        WHEN delivery_days > 3 THEN 'Late (>3 Days)'
        ELSE 'On Time (<= 3 Days)'
    END AS delivery_status,

    COUNT(*) AS total_orders,

    COUNT(*) FILTER (WHERE returned = 'Yes') AS returned_orders,

    ROUND(
        COUNT(*) FILTER (WHERE returned = 'Yes') * 100.0
        / COUNT(*),
        2
    ) AS return_rate_pct

FROM shippingdata
GROUP BY delivery_status
ORDER BY return_rate_pct DESC;




-- Salesman Performance
SELECT 
	retail_sales_people,
	ROUND(SUM(sales),2)AS total_sales,
	ROUND(SUM(profit),2) AS total_profit,
	ROUND((SUM(profit)/SUM(sales))*100,2) AS profit_margin_pct
FROM sales
GROUP BY retail_sales_people
ORDER BY total_sales DESC;

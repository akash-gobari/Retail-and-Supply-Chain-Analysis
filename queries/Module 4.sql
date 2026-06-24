-- Module 4

-- Pareto Principle (80/20) rule

-- Total sales per customer
WITH customers_sales AS (
    SELECT
        customer_id,
        SUM(sales) AS total_sales
    FROM sales
    GROUP BY customer_id
),
-- Ranking customer and cumulative sales
ranked_customer AS (
    SELECT
        customer_id,
        total_sales,
        SUM(total_sales) OVER (
            ORDER BY total_sales DESC
        ) AS running_total,
        (SELECT SUM(sales) FROM sales) AS grand_total
    FROM customers_sales
)

SELECT
    COUNT(customer_id) AS top_customers_count,
    (SELECT COUNT(DISTINCT customer_id) FROM sales) AS total_customers,
    ROUND(
        COUNT(customer_id)::numeric
        / (SELECT COUNT(DISTINCT customer_id) FROM sales)
        * 100,
        2
    ) AS pct_of_cust_gen_80_pct_sales
FROM ranked_customer
-- Customers contribution 80% sales
WHERE running_total <= grand_total * 0.80;



-- Customer Churning
-- CHurn rate
WITH customers_year AS (
    SELECT DISTINCT
        s.customer_id,
        c.year
    FROM sales s
    JOIN calender c
        ON c.date_key = s.orderdate
),
churned AS (
    SELECT customer_id
    FROM customers_year
    GROUP BY customer_id
    HAVING
        COUNT(*) FILTER (WHERE year IN (2015, 2016)) > 0
        AND
        COUNT(*) FILTER (WHERE year IN (2017, 2018)) = 0
)
SELECT
    COUNT(*) AS churned_customers,
    (SELECT COUNT(DISTINCT customer_id) FROM sales) AS total_customers,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(DISTINCT customer_id) FROM sales),
        2
    ) AS churn_rate_pct
FROM churned;


-- Revenue lost due to churn
WITH churned AS (
    SELECT customer_id
    FROM (
        SELECT DISTINCT
            s.customer_id,
            c.year
        FROM sales s
        JOIN calender c
            ON c.date_key = s.orderdate
    ) t
    GROUP BY customer_id
    HAVING
        COUNT(*) FILTER (WHERE year IN (2015,2016)) > 0
        AND
        COUNT(*) FILTER (WHERE year IN (2017,2018)) = 0
)
SELECT
    SUM(sales) AS revenue_from_churned_customers
FROM sales
WHERE customer_id IN (
    SELECT customer_id FROM churned
);


-- Segment that churned the most
WITH customers_year AS (
    SELECT DISTINCT
        s.customer_id,
        c.year
    FROM sales s
    JOIN calender c
        ON c.date_key = s.orderdate
),

churned AS (
    SELECT customer_id
    FROM customers_year
    GROUP BY customer_id
    HAVING
        COUNT(*) FILTER (WHERE year IN (2015, 2016)) > 0
        AND
        COUNT(*) FILTER (WHERE year IN (2017, 2018)) = 0
)

SELECT
    s.segment,
    COUNT(DISTINCT s.customer_id) AS churned_customers
FROM sales s
JOIN churned c
    ON s.customer_id = c.customer_id
GROUP BY s.segment
ORDER BY churned_customers DESC;


-- Region lost the most customers
WITH customers_year AS (
    SELECT DISTINCT
        s.customer_id,
        c.year
    FROM sales s
    JOIN calender c
        ON c.date_key = s.orderdate
),

churned_customers AS (
    SELECT customer_id
    FROM customers_year
    GROUP BY customer_id
    HAVING
        COUNT(*) FILTER (WHERE year IN (2015, 2016)) > 0
        AND
        COUNT(*) FILTER (WHERE year IN (2017, 2018)) = 0
)

SELECT
    s.region,
    COUNT(DISTINCT s.customer_id) AS churned_customers
FROM sales s
JOIN churned_customers cc
    ON s.customer_id = cc.customer_id
GROUP BY s.region
ORDER BY churned_customers DESC;



-- 30-days moving average
WITH daily_sales AS (
    SELECT
        c.date_key AS order_date,
        SUM(s.sales) AS daily_sales
    FROM sales s
    JOIN calender c
        ON c.date_key = s.orderdate
    GROUP BY c.date_key
)

SELECT
    order_date,
    daily_sales,
    ROUND(
        AVG(daily_sales) OVER (
            ORDER BY order_date
            ROWS BETWEEN 29 PRECEDING AND CURRENT ROW
        )::numeric,
        2
    ) AS moving_avg_30_day
FROM daily_sales
ORDER BY order_date;



-- MONTH OVER MONTH GROWTH
WITH monthly_sales AS (
    SELECT
        c.year,
        c.month,
        SUM(s.sales) AS current_month_sales
    FROM sales s
    JOIN calender c
        ON c.date_key = s.orderdate
    GROUP BY c.year, c.month
),
sales_lag AS (
    SELECT
        *,
        LAG(current_month_sales) OVER (
            ORDER BY year, month
        ) AS previous_month_sales
    FROM monthly_sales
)

SELECT
    year,
    month,
    ROUND(current_month_sales, 2) AS current_sales,
    ROUND(previous_month_sales, 2) AS previous_month_sales,
    ROUND(
        (current_month_sales - previous_month_sales)
        / previous_month_sales * 100,
        2
    ) AS mom_growth_pct
FROM sales_lag
ORDER BY year, month;




-- MOST profitable route
SELECT 
	state, city,
	COUNT(order_id) AS total_orders,
	ROUND(SUM(profit),2) AS total_profit,
	ROUND(SUM(profit)/COUNT(order_id),2) AS profit_per_order
	FROM sales
	GROUP BY state, city
	HAVING COUNT(order_id) > 10
	ORDER BY profit_per_order DESC
	LIMIT 5;









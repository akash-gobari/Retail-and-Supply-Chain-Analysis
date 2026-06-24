-- Module1: The Basics & Time Series-- 

-- Year-over-Year (YoY) Sales & Profit Growth-- 
SELECT 
    c.Year,
    ROUND(SUM(s.Sales), 0) AS total_sales,
    ROUND(SUM(s.Profit), 0) AS total_profit,

    ROUND(SUM(s.Profit) / SUM(s.Sales) * 100,2) AS profit_margin_pct,

    ROUND((SUM(s.Sales) - LAG(SUM(s.Sales)) OVER (ORDER BY c.Year))
        / LAG(SUM(s.Sales)) OVER (ORDER BY c.Year) * 100,2) AS sales_growth_pct,

    ROUND((SUM(s.Profit) - LAG(SUM(s.Profit)) OVER (ORDER BY c.Year))
        / LAG(SUM(s.Profit)) OVER (ORDER BY c.Year) * 100,2) AS profit_growth_pct

FROM sales s
JOIN calender c
    ON s.OrderDate = c.date_key
GROUP BY c.Year
ORDER BY c.Year;



-- Seasonality (The weekend effect)
SELECT c.Day_Name,
		SUM(s.Sales) AS total_sales,
		SUM(CASE WHEN s.returned = 'Yes' THEN 1 ELSE 0 END) AS total_returns
FROM sales s
JOIN calender c
On s.orderdate = c.date_key
Group BY c.day_name
Order By total_sales DESC;


-- Finding the Best Quarter

SELECT 
  c.year,
  ROUND(SUM(CASE WHEN c.quarter_q = 'Q1' THEN s.sales ELSE 0 END), 2) AS Q1,
  ROUND(SUM(CASE WHEN c.quarter_q = 'Q2' THEN s.sales ELSE 0 END), 2) AS Q2,
  ROUND(SUM(CASE WHEN c.quarter_q = 'Q3' THEN s.sales ELSE 0 END), 2) AS Q3,
  ROUND(SUM(CASE WHEN c.quarter_q = 'Q4' THEN s.sales ELSE 0 END), 2) AS Q4,
  ROUND(SUM(s.sales), 2)                                                AS yearly_total
FROM sales s
JOIN calender c ON s.orderdate = c.date_key
GROUP BY c.year
ORDER BY c.year;


SELECT c.year,
		c.quarter_q,
		ROUND(SUM(s.sales),2) AS total_sales,
		ROUND(SUM(s.profit), 2) AS total_profit
FROM sales s
JOIN calender c
ON s.orderdate = c.date_key
GROUP BY c.year, c.quarter_q
ORDER BY total_sales DESC
LIMIT 1;



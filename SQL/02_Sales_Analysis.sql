-- 1. Year-wise Revenue

SELECT
    YEAR(o.order_purchase_timestamp) AS Sales_Year,
    COUNT(DISTINCT o.order_id) AS Total_Orders,
    ROUND(SUM(oi.price), 2) AS Product_Revenue,
    ROUND(SUM(oi.freight_value), 2) AS Freight_Revenue,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS Total_Revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY YEAR(o.order_purchase_timestamp)
ORDER BY Sales_Year;


-- 2. Monthly Revenue

SELECT
    YEAR(o.order_purchase_timestamp) AS Sales_Year,
    MONTH(o.order_purchase_timestamp) AS Sales_Month,
    COUNT(DISTINCT o.order_id) AS Total_Orders,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS Total_Revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY
    YEAR(o.order_purchase_timestamp),
    MONTH(o.order_purchase_timestamp)
ORDER BY Sales_Year, Sales_Month;


-- 3. Revenue by Product Category

SELECT
    ct.column2 AS Product_Category,
    COUNT(DISTINCT o.order_id) AS Total_Orders,
    ROUND(SUM(oi.price), 2) AS Product_Revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.column1
GROUP BY ct.column2
ORDER BY Product_Revenue DESC;


-- 4. Top 10 Customer States by Revenue

SELECT TOP 10
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS Total_Orders,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS Total_Revenue
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY c.customer_state
ORDER BY Total_Revenue DESC;


-- 5. Average Order Value

WITH Order_Revenue AS
(
    SELECT
        order_id,
        SUM(price + freight_value) AS Order_Value
    FROM order_items
    GROUP BY order_id
)
SELECT
    COUNT(*) AS Total_Orders,
    ROUND(AVG(Order_Value), 2) AS Average_Order_Value
FROM Order_Revenue;

/* ==========================================
   SELLER PERFORMANCE ANALYSIS
   ========================================== */

-- 1. Top 10 Sellers by Revenue

SELECT TOP 10
    oi.seller_id,
    COUNT(DISTINCT oi.order_id) AS Total_Orders,
    SUM(oi.price) AS Product_Revenue,
    SUM(oi.freight_value) AS Freight_Revenue,
    SUM(oi.price + oi.freight_value) AS Total_Revenue
FROM order_items oi
GROUP BY oi.seller_id
ORDER BY Total_Revenue DESC;


-- 2. Seller Revenue by State

SELECT
    s.seller_state,
    COUNT(DISTINCT s.seller_id) AS Total_Sellers,
    COUNT(DISTINCT oi.order_id) AS Total_Orders,
    SUM(oi.price + oi.freight_value) AS Total_Revenue
FROM sellers s
JOIN order_items oi
    ON s.seller_id = oi.seller_id
GROUP BY s.seller_state
ORDER BY Total_Revenue DESC;


-- 3. Average Revenue per Seller by State

SELECT
    s.seller_state,
    COUNT(DISTINCT s.seller_id) AS Total_Sellers,
    SUM(oi.price + oi.freight_value) AS Total_Revenue,
    SUM(oi.price + oi.freight_value)
        / COUNT(DISTINCT s.seller_id) AS Avg_Revenue_Per_Seller
FROM sellers s
JOIN order_items oi
    ON s.seller_id = oi.seller_id
GROUP BY s.seller_state
ORDER BY Avg_Revenue_Per_Seller DESC;


-- 4. Monthly Seller Revenue Trend

SELECT
    YEAR(o.order_purchase_timestamp) AS Order_Year,
    MONTH(o.order_purchase_timestamp) AS Order_Month,
    COUNT(DISTINCT oi.seller_id) AS Active_Sellers,
    SUM(oi.price + oi.freight_value) AS Total_Revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY
    YEAR(o.order_purchase_timestamp),
    MONTH(o.order_purchase_timestamp)
ORDER BY Order_Year, Order_Month;


-- 5. Monthly Revenue Growth

WITH MonthlyRevenue AS
(
    SELECT
        YEAR(o.order_purchase_timestamp) AS Order_Year,
        MONTH(o.order_purchase_timestamp) AS Order_Month,
        SUM(oi.price + oi.freight_value) AS Total_Revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY
        YEAR(o.order_purchase_timestamp),
        MONTH(o.order_purchase_timestamp)
),
RevenueGrowth AS
(
    SELECT
        Order_Year,
        Order_Month,
        Total_Revenue,
        LAG(Total_Revenue) OVER (
            ORDER BY Order_Year, Order_Month
        ) AS Previous_Month_Revenue
    FROM MonthlyRevenue
)
SELECT
    Order_Year,
    Order_Month,
    Total_Revenue,
    Previous_Month_Revenue,
    ROUND(
        (Total_Revenue - Previous_Month_Revenue)
        * 100.0 / NULLIF(Previous_Month_Revenue, 0),
        2
    ) AS Revenue_Growth_Percentage
FROM RevenueGrowth
ORDER BY Order_Year, Order_Month;

/* ==========================================
   GEOGRAPHICAL SALES ANALYSIS
   ========================================== */

-- 1. Revenue by Customer State

SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS Total_Orders,
    SUM(oi.price + oi.freight_value) AS Total_Revenue
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY c.customer_state
ORDER BY Total_Revenue DESC;


-- 2. Revenue by Brazilian Region

WITH StateRegions AS
(
    SELECT *
    FROM (VALUES
        ('SP','Southeast'), ('RJ','Southeast'),
        ('MG','Southeast'), ('ES','Southeast'),
        ('PR','South'), ('SC','South'), ('RS','South'),
        ('BA','Northeast'), ('SE','Northeast'),
        ('AL','Northeast'), ('PE','Northeast'),
        ('PB','Northeast'), ('RN','Northeast'),
        ('CE','Northeast'), ('PI','Northeast'),
        ('MA','Northeast'),
        ('DF','Central-West'), ('GO','Central-West'),
        ('MT','Central-West'), ('MS','Central-West'),
        ('AM','North'), ('RR','North'), ('AP','North'),
        ('PA','North'), ('AC','North'), ('RO','North'),
        ('TO','North')
    ) AS R(State_Code, Region)
)
SELECT
    R.Region,
    COUNT(DISTINCT o.order_id) AS Total_Orders,
    SUM(oi.price + oi.freight_value) AS Total_Revenue
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN StateRegions R
    ON c.customer_state = R.State_Code
GROUP BY R.Region
ORDER BY Total_Revenue DESC;


-- 3. Average Order Value by Region

WITH StateRegions AS
(
    SELECT *
    FROM (VALUES
        ('SP','Southeast'), ('RJ','Southeast'),
        ('MG','Southeast'), ('ES','Southeast'),
        ('PR','South'), ('SC','South'), ('RS','South'),
        ('BA','Northeast'), ('SE','Northeast'),
        ('AL','Northeast'), ('PE','Northeast'),
        ('PB','Northeast'), ('RN','Northeast'),
        ('CE','Northeast'), ('PI','Northeast'),
        ('MA','Northeast'),
        ('DF','Central-West'), ('GO','Central-West'),
        ('MT','Central-West'), ('MS','Central-West'),
        ('AM','North'), ('RR','North'), ('AP','North'),
        ('PA','North'), ('AC','North'), ('RO','North'),
        ('TO','North')
    ) AS R(State_Code, Region)
),
OrderRevenue AS
(
    SELECT
        o.order_id,
        R.Region,
        SUM(oi.price + oi.freight_value) AS Order_Revenue
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN StateRegions R
        ON c.customer_state = R.State_Code
    GROUP BY o.order_id, R.Region
)
SELECT
    Region,
    COUNT(*) AS Total_Orders,
    SUM(Order_Revenue) AS Total_Revenue,
    AVG(Order_Revenue) AS Average_Order_Value
FROM OrderRevenue
GROUP BY Region
ORDER BY Average_Order_Value DESC;
-- 1. Total Unique Customers

SELECT
    COUNT(DISTINCT customer_unique_id) AS Total_Unique_Customers
FROM customers;


-- 2. One-Time and Repeat Customers

WITH Customer_Orders AS
(
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS Total_Orders
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
)
SELECT
    CASE
        WHEN Total_Orders = 1 THEN 'One-Time Customers'
        ELSE 'Repeat Customers'
    END AS Customer_Type,
    COUNT(*) AS Total_Customers
FROM Customer_Orders
GROUP BY
    CASE
        WHEN Total_Orders = 1 THEN 'One-Time Customers'
        ELSE 'Repeat Customers'
    END;


-- 3. Top 10 Customers by Revenue

SELECT TOP 10
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS Total_Orders,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS Total_Revenue
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY c.customer_unique_id
ORDER BY Total_Revenue DESC;


-- 4. Customer Revenue Segmentation

WITH Customer_Revenue AS
(
    SELECT
        c.customer_unique_id,
        SUM(oi.price + oi.freight_value) AS Total_Revenue
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY c.customer_unique_id
)
SELECT
    CASE
        WHEN Total_Revenue < 100 THEN 'Low Spending'
        WHEN Total_Revenue < 500 THEN 'Medium Spending'
        ELSE 'High Spending'
    END AS Spending_Category,
    COUNT(*) AS Total_Customers
FROM Customer_Revenue
GROUP BY
    CASE
        WHEN Total_Revenue < 100 THEN 'Low Spending'
        WHEN Total_Revenue < 500 THEN 'Medium Spending'
        ELSE 'High Spending'
    END
ORDER BY Total_Customers DESC;


-- 5. Average Revenue per Unique Customer

WITH Customer_Revenue AS
(
    SELECT
        c.customer_unique_id,
        SUM(oi.price + oi.freight_value) AS Total_Revenue
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY c.customer_unique_id
)
SELECT
    COUNT(*) AS Total_Customers,
    ROUND(AVG(Total_Revenue), 2) AS Average_Revenue_Per_Customer
FROM Customer_Revenue;

/* ==========================================
   RFM CUSTOMER SEGMENTATION
   ========================================== */

-- RFM: Recency, Frequency, Monetary Value

WITH CustomerRFM AS
(
    SELECT
        c.customer_unique_id,

        DATEDIFF(
            DAY,
            MAX(o.order_purchase_timestamp),
            (SELECT MAX(order_purchase_timestamp) FROM orders)
        ) AS Recency,

        COUNT(DISTINCT o.order_id) AS Frequency,

        SUM(oi.price + oi.freight_value) AS Monetary

    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)

SELECT
    customer_unique_id,
    Recency,
    Frequency,
    Monetary,

    CASE
        WHEN Frequency >= 3 AND Monetary >= 500
            THEN 'High Value'
        WHEN Frequency >= 2
            THEN 'Medium Value'
        ELSE 'Low Value'
    END AS Customer_Segment

FROM CustomerRFM
ORDER BY Monetary DESC;


-- RFM Customer Segment Summary

WITH CustomerRFM AS
(
    SELECT
        c.customer_unique_id,
        DATEDIFF(
            DAY,
            MAX(o.order_purchase_timestamp),
            (SELECT MAX(order_purchase_timestamp) FROM orders)
        ) AS Recency,
        COUNT(DISTINCT o.order_id) AS Frequency,
        SUM(oi.price + oi.freight_value) AS Monetary
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
CustomerSegments AS
(
    SELECT
        customer_unique_id,
        CASE
            WHEN Frequency >= 3 AND Monetary >= 500
                THEN 'High Value'
            WHEN Frequency >= 2
                THEN 'Medium Value'
            ELSE 'Low Value'
        END AS Customer_Segment
    FROM CustomerRFM
)
SELECT
    Customer_Segment,
    COUNT(*) AS Total_Customers
FROM CustomerSegments
GROUP BY Customer_Segment
ORDER BY Total_Customers DESC;

/* ==========================================
   COHORT & CUSTOMER RETENTION ANALYSIS
   ========================================== */

-- 1. Customer Cohort Month

WITH CustomerFirstPurchase AS
(
    SELECT
        c.customer_unique_id,
        MIN(o.order_purchase_timestamp) AS First_Purchase_Date
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    customer_unique_id,
    DATEFROMPARTS(
        YEAR(First_Purchase_Date),
        MONTH(First_Purchase_Date),
        1
    ) AS Cohort_Month
FROM CustomerFirstPurchase;


-- 2. Monthly Customer Retention

WITH CustomerOrders AS
(
    SELECT DISTINCT
        c.customer_unique_id,
        DATEFROMPARTS(
            YEAR(o.order_purchase_timestamp),
            MONTH(o.order_purchase_timestamp),
            1
        ) AS Order_Month
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
),
CustomerCohorts AS
(
    SELECT
        customer_unique_id,
        MIN(Order_Month) AS Cohort_Month
    FROM CustomerOrders
    GROUP BY customer_unique_id
),
CohortActivity AS
(
    SELECT
        co.Cohort_Month,
        ord.Order_Month,
        DATEDIFF(MONTH, co.Cohort_Month, ord.Order_Month)
            AS Cohort_Age,
        ord.customer_unique_id
    FROM CustomerOrders ord
    JOIN CustomerCohorts co
        ON ord.customer_unique_id = co.customer_unique_id
)
SELECT
    Cohort_Month,
    Cohort_Age,
    COUNT(DISTINCT customer_unique_id) AS Active_Customers
FROM CohortActivity
GROUP BY Cohort_Month, Cohort_Age
ORDER BY Cohort_Month, Cohort_Age;

/* ==========================================
   GEOGRAPHICAL CUSTOMER ANALYSIS
   ========================================== */

-- 1. Customer Distribution by State

SELECT
    customer_state,
    COUNT(DISTINCT customer_unique_id) AS Total_Customers
FROM customers
GROUP BY customer_state
ORDER BY Total_Customers DESC;


-- 2. Customer Distribution by City (Top 15)

SELECT TOP 15
    customer_city,
    customer_state,
    COUNT(DISTINCT customer_unique_id) AS Total_Customers
FROM customers
GROUP BY customer_city, customer_state
ORDER BY Total_Customers DESC;


-- 3. Customer Distribution by Brazilian Region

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
    COUNT(DISTINCT c.customer_unique_id) AS Total_Customers
FROM customers c
JOIN StateRegions R
    ON c.customer_state = R.State_Code
GROUP BY R.Region
ORDER BY Total_Customers DESC;
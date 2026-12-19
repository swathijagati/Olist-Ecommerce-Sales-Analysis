-- 1. Order Status Distribution

SELECT
    order_status,
    COUNT(*) AS Total_Orders,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2
    ) AS Order_Percentage
FROM orders
GROUP BY order_status
ORDER BY Total_Orders DESC;


-- 2. Average Delivery Time

SELECT
    COUNT(*) AS Delivered_Orders,
    ROUND(
        AVG(CAST(
            DATEDIFF(DAY, order_purchase_timestamp,
                     order_delivered_customer_date)
            AS FLOAT)), 2
    ) AS Average_Delivery_Days
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL;


-- 3. On-Time vs Late Deliveries

SELECT
    CASE
        WHEN order_delivered_customer_date >
             order_estimated_delivery_date
            THEN 'Late'
        ELSE 'On Time'
    END AS Delivery_Status,
    COUNT(*) AS Total_Orders,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2
    ) AS Delivery_Percentage
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL
GROUP BY
    CASE
        WHEN order_delivered_customer_date >
             order_estimated_delivery_date
            THEN 'Late'
        ELSE 'On Time'
    END;


-- 4. Late Delivery Percentage by State

SELECT
    c.customer_state,
    COUNT(*) AS Delivered_Orders,
    SUM(
        CASE
            WHEN o.order_delivered_customer_date >
                 o.order_estimated_delivery_date
                THEN 1 ELSE 0
        END
    ) AS Late_Orders,
    ROUND(
        SUM(
            CASE
                WHEN o.order_delivered_customer_date >
                     o.order_estimated_delivery_date
                    THEN 1.0 ELSE 0
            END
        ) * 100.0 / COUNT(*), 2
    ) AS Late_Delivery_Percentage
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY Late_Delivery_Percentage DESC;


-- 5. Average Delivery Time by State

SELECT
    c.customer_state,
    COUNT(*) AS Delivered_Orders,
    ROUND(
        AVG(CAST(
            DATEDIFF(DAY, o.order_purchase_timestamp,
                     o.order_delivered_customer_date)
            AS FLOAT)), 2
    ) AS Average_Delivery_Days
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY Average_Delivery_Days DESC;

/* ==========================================
   GEOGRAPHICAL DELIVERY ANALYSIS
   ========================================== */

-- Late Delivery Percentage by Brazilian Region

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
DeliveryStatus AS
(
    SELECT
        R.Region,
        o.order_id,
        CASE
            WHEN o.order_delivered_customer_date >
                 o.order_estimated_delivery_date
            THEN 1
            ELSE 0
        END AS Is_Late
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    JOIN StateRegions R
        ON c.customer_state = R.State_Code
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_estimated_delivery_date IS NOT NULL
)
SELECT
    Region,
    COUNT(*) AS Total_Delivered_Orders,
    SUM(Is_Late) AS Late_Orders,
    ROUND(
        SUM(Is_Late) * 100.0 / COUNT(*), 2
    ) AS Late_Delivery_Percentage
FROM DeliveryStatus
GROUP BY Region
ORDER BY Late_Delivery_Percentage DESC;
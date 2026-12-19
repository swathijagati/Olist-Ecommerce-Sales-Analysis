-- 1. Payment Method Distribution

SELECT
    payment_type,
    COUNT(DISTINCT order_id) AS Total_Orders,
    ROUND(SUM(payment_value), 2) AS Total_Payment_Value
FROM order_payments
GROUP BY payment_type
ORDER BY Total_Payment_Value DESC;


-- 2. Payment Method Percentage

SELECT
    payment_type,
    ROUND(SUM(payment_value), 2) AS Payment_Value,
    ROUND(
        SUM(payment_value) * 100.0 /
        SUM(SUM(payment_value)) OVER (), 2
    ) AS Payment_Percentage
FROM order_payments
GROUP BY payment_type
ORDER BY Payment_Percentage DESC;


-- 3. Payment Installment Distribution

SELECT
    payment_installments,
    COUNT(DISTINCT order_id) AS Total_Orders
FROM order_payments
GROUP BY payment_installments
ORDER BY payment_installments;


-- 4. Review Score Distribution

SELECT
    review_score,
    COUNT(*) AS Total_Reviews,
    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (), 2
    ) AS Review_Percentage
FROM order_reviews
GROUP BY review_score
ORDER BY review_score DESC;


-- 5. Average Customer Review Score

SELECT
    ROUND(AVG(CAST(review_score AS FLOAT)), 2)
        AS Average_Review_Score,
    COUNT(*) AS Total_Reviews
FROM order_reviews;


-- 6. Positive, Neutral and Negative Reviews

SELECT
    CASE
        WHEN review_score IN (4, 5)
            THEN 'Positive Reviews'
        WHEN review_score = 3
            THEN 'Neutral Reviews'
        ELSE 'Negative Reviews'
    END AS Review_Category,
    COUNT(*) AS Total_Reviews
FROM order_reviews
GROUP BY
    CASE
        WHEN review_score IN (4, 5)
            THEN 'Positive Reviews'
        WHEN review_score = 3
            THEN 'Neutral Reviews'
        ELSE 'Negative Reviews'
    END;


-- 7. Average Review Score by Order Status

SELECT
    o.order_status,
    COUNT(r.review_id) AS Total_Reviews,
    ROUND(AVG(CAST(r.review_score AS FLOAT)), 2)
        AS Average_Review_Score
FROM orders o
JOIN order_reviews r
    ON o.order_id = r.order_id
GROUP BY o.order_status
ORDER BY Average_Review_Score;
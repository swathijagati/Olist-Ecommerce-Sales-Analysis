/*
PROJECT: Olist Sales Performance Analytics
DATABASE: Olist_Sales_Analytics
TOOL: SQL Server Management Studio

DESCRIPTION:
Analyze Olist e-commerce sales data to understand
revenue, customers, products, payments, delivery,
customer satisfaction, and geographical performance.

DATA TABLES:
1. customers
2. orders
3. order_items
4. order_payments
5. order_reviews
6. products
7. sellers
8. geolocation
9. category_translation

AUTHOR: Swathi
*/

-- 1. Total Customers
SELECT
    COUNT(DISTINCT customer_id) AS Total_Customers
FROM customers;


-- 2. Total Orders
SELECT
    COUNT(DISTINCT order_id) AS Total_Orders
FROM orders;


-- 3. Total Products
SELECT
    COUNT(DISTINCT product_id) AS Total_Products
FROM products;


-- 4. Total Sellers
SELECT
    COUNT(DISTINCT seller_id) AS Total_Sellers
FROM sellers;


-- 5. Total Product Revenue
SELECT
    ROUND(SUM(price), 2) AS Total_Product_Revenue
FROM order_items;


-- 6. Total Freight Revenue
SELECT
    ROUND(SUM(freight_value), 2) AS Total_Freight_Revenue
FROM order_items;


-- 7. Total Gross Revenue
SELECT
    ROUND(SUM(price + freight_value), 2) AS Total_Gross_Revenue
FROM order_items;


-- 8. Average Order Value
WITH Order_Revenue AS
(
    SELECT
        order_id,
        SUM(price + freight_value) AS Order_Value
    FROM order_items
    GROUP BY order_id
)
SELECT
    ROUND(AVG(Order_Value), 2) AS Average_Order_Value
FROM Order_Revenue;
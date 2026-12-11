
/* =====================================================
   PROJECT: E-COMMERCE SALES & CUSTOMER ANALYSIS
   DATABASE: EcommerceSalesDB
   DATASETS:
   1. olist_orders_dataset
   2. olist_order_items_dataset
   ===================================================== */

USE EcommerceSalesDB;
GO


/* =====================================================
   STEP 1: ORDERS DATASET RECORD COUNT
   ===================================================== */

SELECT COUNT(*) AS Total_Orders_Records
FROM dbo.olist_orders_dataset;
GO


/* =====================================================
   STEP 2: ORDER ITEMS DATASET RECORD COUNT
   ===================================================== */

SELECT COUNT(*) AS Total_Order_Items_Records
FROM dbo.olist_order_items_dataset;
GO


/* =====================================================
   STEP 3: JOIN ANALYSIS
   ===================================================== */

SELECT TOP 10
    o.order_id,
    o.order_status,
    oi.product_id,
    oi.price,
    oi.freight_value
FROM dbo.olist_orders_dataset AS o
INNER JOIN dbo.olist_order_items_dataset AS oi
    ON o.order_id = oi.order_id;
GO


/* =====================================================
   STEP 4: TOTAL REVENUE ANALYSIS
   ===================================================== */

SELECT
    SUM(price) AS Total_Revenue
FROM dbo.olist_order_items_dataset;
GO


/* =====================================================
   STEP 5: TOTAL ORDERS ANALYSIS
   ===================================================== */

SELECT
    COUNT(DISTINCT order_id) AS Total_Orders
FROM dbo.olist_orders_dataset;
GO


/* =====================================================
   STEP 6: ORDER STATUS ANALYSIS
   ===================================================== */

SELECT
    order_status,
    COUNT(*) AS Total_Orders
FROM dbo.olist_orders_dataset
GROUP BY order_status
ORDER BY Total_Orders DESC;
GO


/* =====================================================
   STEP 7: MONTHLY SALES ANALYSIS
   ===================================================== */

SELECT
    YEAR(o.order_purchase_timestamp) AS Sales_Year,
    MONTH(o.order_purchase_timestamp) AS Sales_Month,
    SUM(oi.price) AS Monthly_Revenue
FROM dbo.olist_orders_dataset AS o
INNER JOIN dbo.olist_order_items_dataset AS oi
    ON o.order_id = oi.order_id
GROUP BY
    YEAR(o.order_purchase_timestamp),
    MONTH(o.order_purchase_timestamp)
ORDER BY
    Sales_Year,
    Sales_Month;
GO


/* =====================================================
   STEP 8: TOP 10 PRODUCTS ANALYSIS
   ===================================================== */

SELECT TOP 10
    product_id,
    COUNT(*) AS Total_Units_Sold,
    SUM(price) AS Total_Revenue
FROM dbo.olist_order_items_dataset
GROUP BY product_id
ORDER BY Total_Units_Sold DESC;
GO


/* =====================================================
   STEP 9: TOP 10 SELLERS ANALYSIS
   ===================================================== */

SELECT TOP 10
    seller_id,
    COUNT(*) AS Total_Items_Sold,
    SUM(price) AS Total_Revenue
FROM dbo.olist_order_items_dataset
GROUP BY seller_id
ORDER BY Total_Revenue DESC;
GO


/* =====================================================
   STEP 10: DELIVERY STATUS ANALYSIS
   ===================================================== */

SELECT
    order_status,
    COUNT(*) AS Total_Orders
FROM dbo.olist_orders_dataset
WHERE order_status IN ('delivered', 'shipped', 'canceled')
GROUP BY order_status
ORDER BY Total_Orders DESC;
GO


/* =====================================================
   STEP 11: LATE DELIVERY ANALYSIS
   ===================================================== */

SELECT
    COUNT(*) AS Late_Delivered_Orders
FROM dbo.olist_orders_dataset
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_delivered_customer_date > order_estimated_delivery_date;
GO


/* =====================================================
   STEP 12: AVERAGE ORDER VALUE (AOV)
   ===================================================== */

SELECT
    CAST(
        SUM(price) * 1.0 / COUNT(DISTINCT order_id)
        AS DECIMAL(18,2)
    ) AS Average_Order_Value
FROM dbo.olist_order_items_dataset;
GO


/* =====================================================
   STEP 13: FREIGHT ANALYSIS
   ===================================================== */

SELECT
    SUM(freight_value) AS Total_Freight,
    AVG(freight_value) AS Average_Freight
FROM dbo.olist_order_items_dataset;
GO


/* =====================================================
   STEP 14: CUSTOMER ANALYSIS
   ===================================================== */

SELECT
    COUNT(DISTINCT customer_id) AS Total_Customers
FROM dbo.olist_orders_dataset;
GO


/* =====================================================
   STEP 15: REPEAT CUSTOMER ANALYSIS
   ===================================================== */

SELECT
    COUNT(*) AS Repeat_Customers
FROM
(
    SELECT customer_id
    FROM dbo.olist_orders_dataset
    GROUP BY customer_id
    HAVING COUNT(order_id) > 1
) AS Customer_Orders;
GO


/* =====================================================
   STEP 16: DAILY SALES ANALYSIS
   ===================================================== */

SELECT
    CAST(o.order_purchase_timestamp AS DATE) AS Order_Date,
    SUM(oi.price) AS Daily_Revenue
FROM dbo.olist_orders_dataset AS o
INNER JOIN dbo.olist_order_items_dataset AS oi
    ON o.order_id = oi.order_id
GROUP BY CAST(o.order_purchase_timestamp AS DATE)
ORDER BY Order_Date;
GO


/* =====================================================
   STEP 17: AVERAGE DELIVERY TIME ANALYSIS
   ===================================================== */

SELECT
    CAST(
        AVG(
            DATEDIFF(
                DAY,
                order_purchase_timestamp,
                order_delivered_customer_date
            ) * 1.0
        ) AS DECIMAL(10,2)
    ) AS Average_Delivery_Days
FROM dbo.olist_orders_dataset
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL;
GO

/* =====================================================
   PAYMENT ANALYSIS
   DATASET: olist_order_payments_dataset
   ===================================================== */

USE EcommerceSalesDB;
GO


/* =====================================================
   STEP 18: PAYMENT DATASET RECORD COUNT
   ===================================================== */

SELECT
    COUNT(*) AS Total_Payment_Records
FROM dbo.olist_order_payments_dataset;
GO


/* =====================================================
   STEP 19: MISSING VALUES ANALYSIS
   ===================================================== */

SELECT
    SUM(CASE WHEN order_id IS NULL THEN 1 ELSE 0 END)
        AS Missing_Order_ID,

    SUM(CASE WHEN payment_type IS NULL THEN 1 ELSE 0 END)
        AS Missing_Payment_Type,

    SUM(CASE WHEN payment_value IS NULL THEN 1 ELSE 0 END)
        AS Missing_Payment_Value

FROM dbo.olist_order_payments_dataset;
GO


/* =====================================================
   STEP 20: TOTAL PAYMENT ANALYSIS
   ===================================================== */

SELECT
    CAST(SUM(payment_value) AS DECIMAL(18,2))
        AS Total_Payment_Amount
FROM dbo.olist_order_payments_dataset;
GO


/* =====================================================
   STEP 21: PAYMENT TYPE ANALYSIS
   ===================================================== */

SELECT
    payment_type,
    COUNT(*) AS Total_Payments,
    CAST(SUM(payment_value) AS DECIMAL(18,2))
        AS Total_Payment_Amount
FROM dbo.olist_order_payments_dataset
GROUP BY payment_type
ORDER BY Total_Payment_Amount DESC;
GO


/* =====================================================
   STEP 22: PAYMENT INSTALLMENT ANALYSIS
   ===================================================== */

SELECT
    payment_installments,
    COUNT(*) AS Total_Payments,
    CAST(SUM(payment_value) AS DECIMAL(18,2))
        AS Total_Payment_Amount
FROM dbo.olist_order_payments_dataset
GROUP BY payment_installments
ORDER BY payment_installments;
GO


/* =====================================================
   STEP 23: AVERAGE PAYMENT ANALYSIS
   ===================================================== */

SELECT
    CAST(AVG(payment_value) AS DECIMAL(18,2))
        AS Average_Payment_Value
FROM dbo.olist_order_payments_dataset;
GO


/* =====================================================
   STEP 24: MULTIPLE PAYMENT ANALYSIS
   ===================================================== */

SELECT
    COUNT(*) AS Orders_With_Multiple_Payments
FROM
(
    SELECT order_id
    FROM dbo.olist_order_payments_dataset
    GROUP BY order_id
    HAVING COUNT(*) > 1
) AS Multiple_Payments;
GO

/* =====================================================
   STEP 25: TOP 10 CUSTOMERS BY PAYMENT
   ===================================================== */

SELECT TOP 10
    o.customer_id,
    COUNT(DISTINCT o.order_id) AS Total_Orders,
    SUM(p.payment_value) AS Total_Payment
FROM dbo.olist_orders_dataset AS o
INNER JOIN dbo.olist_order_payments_dataset AS p
    ON o.order_id = p.order_id
GROUP BY o.customer_id
ORDER BY Total_Payment DESC;
GO


/* =====================================================
   STEP 26: CUSTOMER ORDER FREQUENCY
   ===================================================== */

SELECT TOP 10
    customer_id,
    COUNT(order_id) AS Total_Orders
FROM dbo.olist_orders_dataset
GROUP BY customer_id
ORDER BY Total_Orders DESC;
GO


/* =====================================================
   STEP 27: PAYMENT METHOD COMPARISON
   ===================================================== */

SELECT
    payment_type,
    COUNT(*) AS Total_Transactions,
    SUM(payment_value) AS Total_Amount,
    AVG(payment_value) AS Average_Amount
FROM dbo.olist_order_payments_dataset
GROUP BY payment_type
ORDER BY Total_Amount DESC;
GO


/* =====================================================
   STEP 28: MONTHLY PAYMENT ANALYSIS
   ===================================================== */

SELECT
    YEAR(o.order_purchase_timestamp) AS Sales_Year,
    MONTH(o.order_purchase_timestamp) AS Sales_Month,
    SUM(p.payment_value) AS Monthly_Payment
FROM dbo.olist_orders_dataset AS o
INNER JOIN dbo.olist_order_payments_dataset AS p
    ON o.order_id = p.order_id
GROUP BY
    YEAR(o.order_purchase_timestamp),
    MONTH(o.order_purchase_timestamp)
ORDER BY
    Sales_Year,
    Sales_Month;
GO


/* =====================================================
   STEP 29: CUSTOMER AND PAYMENT JOIN
   ===================================================== */

SELECT TOP 20
    o.customer_id,
    o.order_id,
    o.order_status,
    p.payment_type,
    p.payment_value
FROM dbo.olist_orders_dataset AS o
INNER JOIN dbo.olist_order_payments_dataset AS p
    ON o.order_id = p.order_id
ORDER BY p.payment_value DESC;
GO


/* =====================================================
   STEP 30: FINAL BUSINESS INSIGHTS
   ===================================================== */

SELECT
    (SELECT COUNT(DISTINCT order_id)
     FROM dbo.olist_orders_dataset) AS Total_Orders,

    (SELECT COUNT(DISTINCT customer_id)
     FROM dbo.olist_orders_dataset) AS Total_Customers,

    (SELECT SUM(price)
     FROM dbo.olist_order_items_dataset) AS Total_Revenue,

    (SELECT SUM(payment_value)
     FROM dbo.olist_order_payments_dataset) AS Total_Payments,

    (SELECT COUNT(*)
     FROM dbo.olist_orders_dataset
     WHERE order_status = 'delivered') AS Delivered_Orders;
GO

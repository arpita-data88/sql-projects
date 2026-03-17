-- ============================================================
-- PROJECT   : E-Commerce User Events Funnel Analysis
-- FILE      : UserEventsAnalysis.sql
-- AUTHOR    : Arpita
-- TOOL      : SQL Server (T-SQL)
-- DATABASE  : UserEventsAnalysis
-- TABLE     : user_events
-- ============================================================
--
-- DESCRIPTION:
--   Analyzes e-commerce user behavior from page view to
--   purchase using event-level data. Covers funnel stages,
--   traffic source quality, revenue metrics, customer
--   segmentation, and daily conversion trends.
--
-- ============================================================
--  QUERY INDEX
-- ============================================================
--  Q01  Data Exploration       : Row count, event types, users
--  Q02  Event Distribution     : Activity volume per event type
--  Q03  Funnel Analysis        : Stage counts + conversion rates
--  Q04  Traffic Source         : Views / cart / purchase by source
--  Q05  User Journey           : Avg time  view → cart → purchase
--  Q06  Customer Segmentation  : One-time vs repeat buyers
--  Q07  Revenue Funnel         : AOV, revenue per buyer / visitor
--  Q08  Worst Converting       : Top 10 low-conversion products
--  Q09  Purchase Distribution  : How often users buy
--  Q10  Funnel Drop-off        : Users lost at each stage
--  Q11  Daily Conversion Trend : Day-by-day funnel performance
--
-- ============================================================
--  KEY TECHNIQUES USED
-- ============================================================
--  CTEs (WITH clause)          : Readable multi-step logic
--  Conditional aggregation     : CASE WHEN inside COUNT / SUM
--  NULLIF()                    : Safe division, no div/0 errors
--  TRY_CONVERT()               : Fault-tolerant date casting
--  DATEDIFF + CAST FLOAT       : Precise time-gap calculations
--  Rolling 30-day window       : MAX(event_date) - 30 days
-- ============================================================


 
USE MASTER

CREATE DATABASE UserEventsAnalysis;

USE UserEventsAnalysis;

SELECT *
FROM user_events ;


-- QUERY 1.  DATA EXPLORATION --

-- checks dataset size --
SELECT COUNT(*) AS total_events
FROM user_events ;

-- checks event types --
SELECT DISTINCT event_type
FROM user_events ;

-- checks unique users --
SELECT COUNT(DISTINCT USER_ID) AS total_users
FROM user_events ;


-- QUERY 2.  EVENT DISTRIBUTION --

-- understanding user activity behavior
SELECT 
     event_type,
     COUNT(*) AS total_events
FROM user_events
GROUP BY event_type
ORDER BY total_events DESC ;


-- counting unique users at each stage --
SELECT 
     event_type,
     COUNT(DISTINCT user_id) AS users
FROM user_events
GROUP BY event_type
ORDER BY users DESC ;


-- QUERY 3.  FUNNEL ANALYSIS --

-- QUERY 3.(1).  DEFINE SALES FUNNEL AND DIFFERENT STAGES --

WITH funnel_stages AS (

SELECT
    COUNT(DISTINCT CASE WHEN event_type='page_view' THEN user_id END) AS stage_1_views,
    COUNT(DISTINCT CASE WHEN event_type='add_to_cart' THEN user_id END) AS stage_2_cart,
    COUNT(DISTINCT CASE WHEN event_type='checkout_start' THEN user_id END) AS stage_3_checkout,
    COUNT(DISTINCT CASE WHEN event_type='payment_info' THEN user_id END) AS stage_4_payment,
    COUNT(DISTINCT CASE WHEN event_type='purchase' THEN user_id END) AS stage_5_purchase
FROM user_events 

WHERE TRY_CONVERT(DATE, event_date) >= DATEADD(DAY, -30, 
(SELECT MAX(TRY_CONVERT(DATE, event_date))
FROM user_events)))

SELECT * 
FROM funnel_stages ;

-- QUERY 3.(2).  CONVERSION RATES THROUGH THE FUNNEL --

WITH funnel_stages AS (

SELECT
    COUNT(DISTINCT CASE WHEN event_type='page_view' THEN user_id END) AS stage_1_views,
    COUNT(DISTINCT CASE WHEN event_type='add_to_cart' THEN user_id END) AS stage_2_cart,
    COUNT(DISTINCT CASE WHEN event_type='checkout_start' THEN user_id END) AS stage_3_checkout,
    COUNT(DISTINCT CASE WHEN event_type='payment_info' THEN user_id END) AS stage_4_payment,
    COUNT(DISTINCT CASE WHEN event_type='purchase' THEN user_id END) AS stage_5_purchase
FROM user_events 

WHERE TRY_CONVERT(DATE, event_date) >= DATEADD(DAY, -30, 
(SELECT MAX(TRY_CONVERT(DATE, event_date))
FROM user_events)))

SELECT
      stage_1_views,
      stage_2_cart,
      ROUND(stage_2_cart * 100.0 / NULLIF(stage_1_views, 0), 2) AS view_to_cart_rate,

      stage_3_checkout,
      ROUND(stage_3_checkout * 100 / NULLIF(stage_2_cart, 0), 2) AS cart_to_checkout_rate,

      stage_4_payment,
      ROUND(stage_4_payment * 100 / NULLIF(stage_3_checkout, 0), 2) AS checkout_to_payment_rate,

      stage_5_purchase,
      ROUND(stage_5_purchase * 100 / NULLIF(stage_4_payment, 0), 2) AS payment_to_purchase_rate,

      ROUND(stage_5_purchase * 100 / NULLIF(stage_1_views, 0), 2) AS overall_conversion_rate

FROM funnel_stages ;


-- QUERY 4. TRAFFIC SOURCE PERFORMANCE -- 

WITH source_funnel AS (

SELECT
    traffic_source,
    COUNT(DISTINCT CASE WHEN event_type='page_view' THEN user_id END) AS views,
    COUNT(DISTINCT CASE WHEN event_type='add_to_cart' THEN user_id END) AS cart,
    COUNT(DISTINCT CASE WHEN event_type='purchase' THEN user_id END) AS purchase
FROM user_events 

WHERE TRY_CONVERT(DATE, event_date) >= DATEADD(DAY, -30, 
(SELECT MAX(TRY_CONVERT(DATE, event_date))
FROM user_events))

GROUP BY traffic_source

)

SELECT
     traffic_source,
     views,
     cart,
     purchase,
     ROUND(cart * 100.0 / NULLIF(views, 0), 2) AS cart_conversion_rate,
     ROUND(purchase * 100/ NULLIF(views, 0), 2) AS purchase_conversion_rate,
     ROUND(purchase * 100/ NULLIF(cart, 0), 2)AS cart_to_purchase_conversion_rate

FROM source_funnel
ORDER BY purchase DESC ;


-- QUERY 5. USER JOURNEY ANALYSIS --

WITH user_journey AS (
 
SELECT
       user_id,
       MIN(CASE WHEN event_type='page_view' THEN event_date END) AS view_time,
       MIN(CASE WHEN event_type='add_to_cart' THEN event_date END) AS cart_time,
       MIN(CASE WHEN event_type='purchase' THEN event_date END) AS purchase_time
  
FROM user_events

WHERE TRY_CONVERT(DATE, event_date) >= DATEADD(DAY, -30, 
(SELECT MAX(TRY_CONVERT(DATE, event_date))
FROM user_events))

GROUP BY user_id
HAVING MIN(CASE WHEN event_type='purchase' THEN event_date END) IS NOT NULL 

)

SELECT
     COUNT(*) AS converted_users,

     ROUND(AVG(CAST(DATEDIFF(MINUTE, 
          TRY_CONVERT(DATETIME2, view_time), 
          TRY_CONVERT(DATETIME2, cart_time)) AS FLOAT)), 2)     AS avg_view_to_cart_minutes,

     ROUND(AVG(CAST(DATEDIFF(MINUTE, 
          TRY_CONVERT(DATETIME2, cart_time), 
          TRY_CONVERT(DATETIME2, purchase_time)) AS FLOAT)), 2) AS avg_cart_to_purchase_minutes,

     ROUND(AVG(CAST(DATEDIFF(MINUTE, 
          TRY_CONVERT(DATETIME2, view_time), 
          TRY_CONVERT(DATETIME2, purchase_time)) AS FLOAT)), 2) AS avg_total_journey_minutes

FROM user_journey ;


-- QUERY 6. CUSTOMER SEGMENTATION --

WITH purchase_counts AS (

SELECT 
     user_id,
     COUNT(*) AS total_purchases
FROM user_events
WHERE event_type='purchase'
GROUP BY user_id

)
SELECT
     CASE WHEN total_purchases =1 THEN 'One Time Buyer' ELSE 'Repeat Customer' END AS customer_type,
     COUNT(*) AS total_users
FROM purchase_counts
GROUP BY CASE WHEN total_purchases =1 THEN 'One Time Buyer' ELSE 'Repeat Customer' END ;


-- QUERY 7. REVENUE FUNNEL ANALYSIS --

WITH funnel_revenue AS (

SELECT
     COUNT(DISTINCT CASE WHEN event_type='page_view' THEN user_id END) AS total_visitors,
     COUNT(DISTINCT CASE WHEN event_type='purchase' THEN user_id END) AS total_buyers,
     SUM(CASE WHEN event_type='purchase' THEN amount END) AS total_revenue,
     COUNT(CASE WHEN event_type='purchase' THEN 1 END) AS total_orders

FROM user_events

WHERE TRY_CONVERT(DATE, event_date) >= DATEADD(DAY, -30, 
(SELECT MAX(TRY_CONVERT(DATE, event_date))
FROM user_events))

)

SELECT 
     total_visitors,
     total_buyers,
     total_orders,
     total_revenue,
     ROUND(CAST(total_revenue AS FLOAT) / NULLIF(total_orders,   0), 2) AS avg_order_value,
     ROUND(CAST(total_revenue AS FLOAT) / NULLIF(total_buyers,   0), 2) AS revenue_per_buyer,
     ROUND(CAST(total_revenue AS FLOAT) / NULLIF(total_visitors, 0), 2) AS revenue_per_visitor

FROM funnel_revenue;


-- QUERY 8. TOP 10 WORST CONVERTING PRODUCTS --

SELECT TOP 10
      product_id,
      SUM(CASE WHEN event_type='page_view' THEN 1 ELSE 0 END) AS views,
      SUM(CASE WHEN event_type='purchase'  THEN 1 ELSE 0 END) AS purchases,
      SUM(CASE WHEN event_type='purchase'  THEN 1 ELSE 0 END) * 100
      /
      NULLIF(SUM(CASE WHEN event_type='page_view' THEN 1 ELSE 0 END),0) AS conversion_rate
FROM user_events
GROUP BY product_id
HAVING SUM(CASE WHEN event_type='page_view' THEN 1 ELSE 0 END) > 0
ORDER BY conversion_rate ASC ;


-- QUERY 9. ACTUAL PURCHASE DISTRIBUTION --

SELECT
purchase_count,
COUNT(*) AS number_of_users
FROM (
 SELECT
 user_id,
 COUNT(*) AS purchase_count
 FROM user_events
 WHERE event_type='purchase'
 GROUP BY user_id
) t
GROUP BY purchase_count
ORDER BY purchase_count DESC;


-- QUERY 10. FUNNEL DROP-OFF ANALYSIS  --

WITH funnel AS (

SELECT
      user_id,
      MAX(CASE WHEN event_type='page_view' THEN 1 ELSE 0 END) AS viewed,
      MAX(CASE WHEN event_type='add_to_cart' THEN 1 ELSE 0 END) AS added_to_cart,
      MAX(CASE WHEN event_type='checkout_start' THEN 1 ELSE 0 END) AS checkout_started,
      MAX(CASE WHEN event_type='payment_info' THEN 1 ELSE 0 END) AS payment_entered,
      MAX(CASE WHEN event_type='purchase' THEN 1 ELSE 0 END) AS purchased

FROM user_events
GROUP BY user_id

),

stage_counts AS (

SELECT
     SUM(viewed) AS view_users,
     SUM(added_to_cart) AS cart_users,
     SUM(checkout_started) AS checkout_users,
     SUM(payment_entered) AS payment_users,
     SUM(purchased) AS purchase_users

FROM funnel

)

SELECT
     view_users,
     cart_users,
     checkout_users,
     payment_users,
     purchase_users,

     ROUND(cart_users * 100.0 / NULLIF(view_users, 0), 2)     AS view_to_cart_conversion,
     ROUND(checkout_users*100/  NULLIF(cart_users, 0), 2)     AS cart_to_checkout_conversion,
     ROUND(payment_users*100/   NULLIF(checkout_users, 0), 2) AS checkout_to_payment_conversion,
     ROUND(purchase_users*100/  NULLIF(payment_users,0), 2)   AS payment_to_purchase_conversion

FROM stage_counts ;


-- QUERY 11.  DAILY CONVERSION TREND --

-- tracks daily funnel performance over time for trend analysis --

SELECT 
    TRY_CONVERT(DATE, event_date) AS event_day,
    COUNT(DISTINCT CASE WHEN event_type='page_view'   THEN user_id END) AS daily_views,
    COUNT(DISTINCT CASE WHEN event_type='add_to_cart' THEN user_id END) AS daily_cart,
    COUNT(DISTINCT CASE WHEN event_type='purchase'    THEN user_id END) AS daily_purchases,
    ROUND(
        COUNT(DISTINCT CASE WHEN event_type='purchase' THEN user_id END) * 100.0 /
        NULLIF(COUNT(DISTINCT CASE WHEN event_type='page_view' THEN user_id END), 0)
    , 2) AS daily_conversion_rate
FROM user_events
GROUP BY TRY_CONVERT(DATE, event_date)
ORDER BY TRY_CONVERT(DATE, event_date) ;


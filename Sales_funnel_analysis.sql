SELECT * FROM `portfolio-analytics-491402.sql_practice.user_events` LIMIT 10

WITH funnel_stages AS (

  SELECT 
    COUNT(DISTINCT CASE WHEN event_type = "page_view" THEN user_id END) AS stage1_view,
    COUNT(DISTINCT CASE WHEN event_type = "add_to_cart" THEN user_id END) AS stage2_cart,
    COUNT(DISTINCT CASE WHEN event_type = "checkout_start" THEN user_id END) AS stage3_checkout,
    COUNT(DISTINCT CASE WHEN event_type = "payment_info" THEN user_id END) AS stage4_payment,
    COUNT(DISTINCT CASE WHEN event_type = "puchase" THEN user_id END) AS stage5_puchase
    
  FROM `portfolio-analytics-491402.sql_practice.user_events`

  WHERE event_date >= TIMESTAMP(DATE_SUB('2026-01-01', interval 30 DAY)) 
    
) 

SELECT * FROM funnel_stages

-- conversion rate stage 1-2

WITH funnel_stages AS (

  SELECT 
    COUNT(DISTINCT CASE WHEN event_type = "page_view" THEN user_id END) AS stage1_views,
    COUNT(DISTINCT CASE WHEN event_type = "add_to_cart" THEN user_id END) AS stage2_cart,
    COUNT(DISTINCT CASE WHEN event_type = "checkout_start" THEN user_id END) AS stage3_checkout,
    COUNT(DISTINCT CASE WHEN event_type = "payment_info" THEN user_id END) AS stage4_payment,
    COUNT(DISTINCT CASE WHEN event_type = "purchase" THEN user_id END) AS stage5_purchase
    
  FROM `portfolio-analytics-491402.sql_practice.user_events`

  WHERE event_date >= TIMESTAMP(DATE_SUB('2026-01-01', interval 30 DAY)) 
    
) 

SELECT 
  stage1_views,
  stage2_cart,
  ROUND( stage2_cart * 100/ stage1_views ) AS views_to_cart_rate,
  stage3_checkout,
  ROUND( stage3_checkout * 100/ stage2_cart ) AS cart_to_checkout_rate,
  stage4_payment,
  ROUND( stage4_payment * 100/ stage3_checkout ) AS checkout_to_payment_rate,
  stage5_purchase,
  ROUND( stage5_purchase * 100/ stage4_payment ) AS payment_to_purchase_rate,
  ROUND( stage5_purchase * 100/ stage1_views ) AS overall_conversion_rate
FROM funnel_stages


-- conversion by source

WITH source_funnel AS (
   SELECT 
    traffic_source,
    COUNT(DISTINCT CASE WHEN event_type = "page_view" THEN user_id END) AS stage1_views,
    COUNT(DISTINCT CASE WHEN event_type = "add_to_cart" THEN user_id END) AS stage2_cart,
    COUNT(DISTINCT CASE WHEN event_type = "checkout_start" THEN user_id END) AS stage3_checkout,
    COUNT(DISTINCT CASE WHEN event_type = "payment_info" THEN user_id END) AS stage4_payment,
    COUNT(DISTINCT CASE WHEN event_type = "purchase" THEN user_id END) AS stage5_purchase
    
  FROM `portfolio-analytics-491402.sql_practice.user_events`

  WHERE event_date >= TIMESTAMP(DATE_SUB('2026-01-01', interval 30 DAY)) 
  GROUP BY traffic_source   
)

SELECT
    traffic_source,
    stage1_views,
    stage2_cart,
    stage5_purchase,
    ROUND( stage2_cart * 100/ stage1_views ) AS cart_converted,
    ROUND( stage5_purchase * 100/ stage1_views ) AS purchase_converted,
    ROUND( stage5_purchase * 100/ stage2_cart ) AS purchase_cart_conversion
    
  FROM source_funnel

--conversion by time

WITH time_funnel AS (
   SELECT 
    user_id,
    MIN( CASE WHEN event_type = "page_view" THEN event_date END) AS view_time,
    MIN( CASE WHEN event_type = "add_to_cart" THEN event_date END) AS cart_time,
    MIN( CASE WHEN event_type = "purchase" THEN event_date END) AS purchase_time
    
  FROM `portfolio-analytics-491402.sql_practice.user_events`

  WHERE event_date >= TIMESTAMP(DATE_SUB('2026-01-01', interval 30 DAY))
  GROUP BY user_id 
  HAVING  MIN( CASE WHEN event_type = "purchase" THEN event_date END) IS NOT NULL 
)

SELECT 
count(*) AS Purchasers,
ROUND(AVG(timestamp_diff(cart_time, view_time, MINUTE)),2) AS view_to_cart,
ROUND(AVG(timestamp_diff(purchase_time, cart_time, MINUTE)),2) AS cart_to_purchase,
ROUND(AVG(timestamp_diff(purchase_time, view_time, MINUTE)),2) AS view_to_purchase
FROM time_funnel



-- conversion by revenue

WITH revenue_funnel AS (
   SELECT 
    
    count(DISTINCT CASE WHEN event_type = "page_view" THEN user_id END) AS total_visitors,
    COUNT(DISTINCT CASE WHEN event_type = "purchase" THEN user_id END) AS total_buyers,
    ROUND(SUM( CASE WHEN event_type = "purchase" THEN amount END),2) AS total_purchases,
    ROUND(COUNT( CASE WHEN event_type = "purchase" THEN 1 END),2) AS total_orders
    
    
  FROM `portfolio-analytics-491402.sql_practice.user_events`

  WHERE event_date >= TIMESTAMP(DATE_SUB('2026-01-01', interval 30 DAY))
)

SELECT
  total_visitors,
  total_buyers,
  total_purchases,
  total_orders,
  total_purchases/total_orders AS avg_order,
  total_purchases/total_buyers AS revenue_per_buyer,
  total_purchases/total_visitors AS revenue_per_visitor

FROM revenue_funnel

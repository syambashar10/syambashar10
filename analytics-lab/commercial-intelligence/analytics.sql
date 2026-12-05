CREATE VIEW order_fact AS
WITH lines AS(SELECT order_id,SUM(quantity*unit_cents) booked FROM item GROUP BY order_id),p AS(SELECT order_id,SUM(CASE WHEN kind='capture' THEN amount_cents ELSE 0 END) captured,SUM(CASE WHEN kind='refund' THEN amount_cents ELSE 0 END) refunded FROM payment GROUP BY order_id)
SELECT o.*,CASE WHEN status='complete' THEN booked ELSE 0 END booked_cents,COALESCE(captured,0) captured_cents,COALESCE(refunded,0) refunded_cents,COALESCE(captured,0)-COALESCE(refunded,0) net_cents FROM orders o JOIN lines USING(order_id) LEFT JOIN p USING(order_id);
CREATE VIEW mart_monthly_revenue AS
WITH m AS(SELECT substr(order_date,1,7) month,COUNT(*) orders,SUM(status='complete') completed,SUM(booked_cents) booked_cents,SUM(captured_cents) captured_cents,SUM(refunded_cents) refunded_cents,SUM(net_cents) net_cents FROM order_fact GROUP BY month)
SELECT *,booked_cents-captured_cents unpaid_cents,ROUND(100.0*(net_cents-LAG(net_cents) OVER(ORDER BY month))/NULLIF(LAG(net_cents) OVER(ORDER BY month),0),2) mom_net_pct FROM m ORDER BY month;
CREATE VIEW mart_cohort_retention AS
WITH activity AS(SELECT DISTINCT customer_id,substr(order_date,1,7) active_month FROM order_fact WHERE status='complete'),
firsts AS(SELECT customer_id,MIN(active_month) cohort FROM activity GROUP BY customer_id),sizes AS(SELECT cohort,COUNT(*) cohort_size FROM firsts GROUP BY cohort),
age AS(SELECT a.customer_id,f.cohort,(CAST(substr(active_month,1,4) AS INT)-CAST(substr(cohort,1,4) AS INT))*12+CAST(substr(active_month,6,2) AS INT)-CAST(substr(cohort,6,2) AS INT) month_index FROM activity a JOIN firsts f USING(customer_id)),
agg AS(SELECT cohort,month_index,COUNT(*) active_customers FROM age GROUP BY cohort,month_index)
SELECT a.*,s.cohort_size,ROUND(100.0*active_customers/cohort_size,2) retention_pct FROM agg a JOIN sizes s USING(cohort) ORDER BY cohort,month_index;
CREATE VIEW mart_customer_segments AS
WITH rfm AS(SELECT customer_id,CAST(julianday('2027-01-01')-julianday(MAX(order_date)) AS INT) recency_days,COUNT(*) frequency,SUM(net_cents) monetary_cents FROM order_fact WHERE status='complete' GROUP BY customer_id),
scores AS(SELECT *,NTILE(5) OVER(ORDER BY recency_days DESC,customer_id) r,NTILE(5) OVER(ORDER BY frequency,customer_id) f,NTILE(5) OVER(ORDER BY monetary_cents,customer_id) m FROM rfm)
SELECT *,CASE WHEN r>=4 AND f>=4 AND m>=4 THEN 'High value recent' WHEN r<=2 AND f>=3 THEN 'Retention watch' WHEN r>=4 AND f<=2 THEN 'Recent low frequency' ELSE 'Core' END segment FROM scores ORDER BY monetary_cents DESC,customer_id;
CREATE VIEW mart_channel_performance AS SELECT c.channel,COUNT(DISTINCT o.customer_id) customers,COUNT(*) completed_orders,SUM(net_cents) net_cents,ROUND(1.0*SUM(net_cents)/COUNT(*),2) avg_order_cents FROM order_fact o JOIN customer c USING(customer_id) WHERE status='complete' GROUP BY c.channel ORDER BY net_cents DESC;
CREATE VIEW quality_checks AS SELECT 'order grain',ABS(COUNT(*)-10000) violations FROM order_fact UNION ALL SELECT 'payment reconciliation',ABS((SELECT SUM(net_cents) FROM order_fact)-(SELECT SUM(CASE WHEN kind='capture' THEN amount_cents ELSE -amount_cents END) FROM payment)) UNION ALL SELECT 'refund exceeds capture',COUNT(*) FROM order_fact WHERE refunded_cents>captured_cents UNION ALL SELECT 'cohort denominator',COUNT(*) FROM mart_cohort_retention WHERE active_customers>cohort_size OR (month_index=0 AND active_customers<>cohort_size) UNION ALL SELECT 'cancelled has revenue',COUNT(*) FROM order_fact WHERE status='cancelled' AND net_cents<>0;

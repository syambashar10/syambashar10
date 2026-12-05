CREATE VIEW reconciliation AS
WITH req AS (SELECT *,ROW_NUMBER() OVER(PARTITION BY event_id,venue_id,asset_id ORDER BY revision DESC) rn,LAG(required) OVER(PARTITION BY event_id,venue_id,asset_id ORDER BY revision) prior FROM requirement),
ins AS (SELECT *,ROW_NUMBER() OVER(PARTITION BY event_id,venue_id,asset_id ORDER BY round DESC) rn FROM inspection)
SELECT r.event_id,r.venue_id,r.asset_id,r.required,r.required-r.prior demand_change,
i.round,COALESCE(i.present-i.damaged,0) usable,
MAX(0,r.required-COALESCE(i.present-i.damaged,0)) shortage,
MAX(0,COALESCE(i.present-i.damaged,0)-r.required) surplus,a.criticality,
CASE WHEN i.round IS NULL OR i.round<2 THEN 1 ELSE 0 END needs_recheck
FROM req r LEFT JOIN ins i ON i.event_id=r.event_id AND i.venue_id=r.venue_id AND i.asset_id=r.asset_id AND i.rn=1 JOIN asset a ON a.asset_id=r.asset_id WHERE r.rn=1;
CREATE VIEW mart_event_readiness AS
SELECT e.name event,SUM(required) required,SUM(usable) usable,SUM(shortage) shortage,SUM(surplus) surplus,ROUND(100.0*(SUM(required)-SUM(shortage))/NULLIF(SUM(required),0),2) readiness_pct,SUM(needs_recheck) stale_inspections FROM reconciliation r JOIN event e USING(event_id) GROUP BY e.event_id ORDER BY e.event_id;
CREATE VIEW mart_zone_variance AS SELECT event_id,v.zone,SUM(demand_change) net_requirement_change,SUM(shortage) shortage,SUM(CASE WHEN shortage>0 AND criticality=3 THEN 1 ELSE 0 END) critical_exceptions FROM reconciliation r JOIN venue v USING(venue_id) GROUP BY event_id,v.zone ORDER BY event_id,v.zone;
CREATE VIEW mart_priority_queue AS SELECT event_id,v.name venue,a.name asset,required,usable,shortage,needs_recheck,shortage*r.criticality+5*needs_recheck risk_score,DENSE_RANK() OVER(PARTITION BY event_id ORDER BY shortage*r.criticality+5*needs_recheck DESC) priority FROM reconciliation r JOIN venue v USING(venue_id) JOIN asset a USING(asset_id) WHERE shortage>0 OR needs_recheck=1 ORDER BY event_id,priority,venue,asset;
CREATE VIEW quality_checks AS SELECT 'latest requirement grain' test,ABS(COUNT(*)-3*66*6) violations FROM reconciliation UNION ALL SELECT 'negative or inconsistent shortages',COUNT(*) FROM reconciliation WHERE shortage<0 OR surplus<0 OR required-usable<>shortage-surplus UNION ALL SELECT 'invalid inspection',COUNT(*) FROM inspection WHERE damaged>present UNION ALL SELECT 'missing baseline',COUNT(*) FROM reconciliation WHERE demand_change IS NULL;

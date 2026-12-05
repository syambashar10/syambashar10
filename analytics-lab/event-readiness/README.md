# Event Readiness & Asset Control

![Project architecture](architecture.svg)

**Status:** runnable synthetic portfolio case study (AI-assisted development). Not a production deployment or a claim about a real organization.

## Business problem

How can an event operations team reconcile changing furniture and equipment requirements with physical counts before handover?

## Data model & grain

One requirement per event, venue, asset category and revision; one inspection per requirement key and inspection round. The latest revision and inspection are selected independently, then reconciled.

`warehouse.sql` defines normalized tables, deterministic synthetic data, constraints and indexes. `analytics.sql` contains transformation and reporting views; the shared Python runner exports each mart and checks invariants.

## KPI definitions

Readiness = required units covered / required units, capped at requirement grain. Excess at one venue does not offset a shortage elsewhere. Inspections before round 2 are flagged as stale. Priority = shortage × criticality + 5 × recheck flag; this is a transparent heuristic, not an optimized dispatch policy.

## Reports

`mart_event_readiness` (executive KPIs), `mart_zone_variance` (scope changes), `mart_priority_queue` (actionable exception list).

## Technical depth

Composite primary keys, referential integrity, latest-record deduplication, LAG, DENSE_RANK, conditional aggregation, exception reporting.

## Reproduce

From the repository root run `python analytics-lab/run.py`. Open `analytics-lab/event-readiness/outputs/dashboard.html` and inspect `summary.json` plus the complete CSV exports. The report is generated from actual query results, not a mockup. Import CSVs into a BI tool if desired.

## Quality and limitations

The runner asserts all case-specific checks, foreign-key consistency and SQLite integrity. Review the SQL before adapting it; synthetic patterns are not realistic demand forecasts or business outcomes. Do not infer real operational performance from these outputs.

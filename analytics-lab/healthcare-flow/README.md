# Healthcare Flow & Waiting-Time Analytics

![Project architecture](architecture.svg)

**Status:** runnable synthetic portfolio case study (AI-assisted development). Not a production deployment or a claim about a real organization.

## Business problem

Which specialties and time periods have the greatest waiting-time burden, and where should a service manager investigate?

## Data model & grain

One row per synthetic encounter, linked to a specialty and a single arrival timestamp. Service and discharge are nullable for patients not served.

`warehouse.sql` defines normalized tables, deterministic synthetic data, constraints and indexes. `analytics.sql` contains transformation and reporting views; the shared Python runner exports each mart and checks invariants.

## KPI definitions

Waiting time = arrival to service start, completed encounters only; nearest-rank P50/P90; SLA breach denominator is completed encounters; unserved encounters reported separately. Rolling window = latest seven observed specialty dates, not necessarily seven calendar days. Synthetic data cannot establish clinical or staffing recommendations.

## Reports

`mart_specialty_sla`, `mart_daily_flow`, `mart_hourly_demand`.

## Technical depth

Timestamp transformations, nearest-rank percentiles with windows, rolling weighted averages, conditional aggregation, denominator control and quality checks.

## Reproduce

From the repository root run `python analytics-lab/run.py`. Open `analytics-lab/healthcare-flow/outputs/dashboard.html` and inspect `summary.json` plus the complete CSV exports. The report is generated from actual query results, not a mockup. Import CSVs into a BI tool if desired.

## Quality and limitations

The runner asserts all case-specific checks, foreign-key consistency and SQLite integrity. Review the SQL before adapting it; synthetic patterns are not realistic demand forecasts or business outcomes. Do not infer real operational performance from these outputs.

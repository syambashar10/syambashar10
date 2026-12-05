# Commercial Revenue & Customer Intelligence

![Project architecture](architecture.svg)

**Status:** runnable synthetic portfolio case study (AI-assisted development). Not a production deployment or a claim about a real organization.

## Business problem

Can a commercial team reconcile booked sales and collected payments, measure repeat purchase behavior and target retention analysis?

## Data model & grain

Customer dimension, order header, order line grain and payment transaction grain; aggregate lines and payments separately before joining to avoid fan-out.

`warehouse.sql` defines normalized tables, deterministic synthetic data, constraints and indexes. `analytics.sql` contains transformation and reporting views; the shared Python runner exports each mart and checks invariants.

## KPI definitions

All money is stored as integer cents. Net collections = captured payments minus refunds; booked revenue is a separate metric. Cohorts use first completed order month; only observed active periods appear, so missing cohort-months should be rendered as zero for a full heatmap. RFM quintiles use deterministic customer-ID tie breaks; they are exploratory, not validated propensity scores.

## Reports

`mart_monthly_revenue`, `mart_cohort_retention`, `mart_customer_segments`, `mart_channel_performance`.

## Technical depth

Fact grain, fan-out prevention, financial reconciliation, LAG, cohort calculations, NTILE, segmentation, channel KPIs.

## Reproduce

From the repository root run `python analytics-lab/run.py`. Open `analytics-lab/commercial-intelligence/outputs/dashboard.html` and inspect `summary.json` plus the complete CSV exports. The report is generated from actual query results, not a mockup. Import CSVs into a BI tool if desired.

## Quality and limitations

The runner asserts all case-specific checks, foreign-key consistency and SQLite integrity. Review the SQL before adapting it; synthetic patterns are not realistic demand forecasts or business outcomes. Do not infer real operational performance from these outputs.

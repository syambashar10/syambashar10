# Analytics Engineering Lab

Three end-to-end, AI-assisted **synthetic portfolio case studies** connecting SQL data modeling, business analytics, reporting and reproducibility. No employer, patient, or real customer data is included. Review and reproduce the work before presenting it in an interview.

| Case study | Business question | SQL techniques |
|---|---|---|
| [Event Readiness & Asset Control](event-readiness/) | How can an event operations team reconcile changing furniture and equipment requirements with physical counts before handover? | Composite primary keys, referential integrity, latest-record deduplication, LAG, DENSE_RANK, conditional aggregation, exception reporting. |
| [Healthcare Flow & Waiting-Time Analytics](healthcare-flow/) | Which specialties and time periods have the greatest waiting-time burden, and where should a service manager investigate? | Timestamp transformations, nearest-rank percentiles with windows, rolling weighted averages, conditional aggregation, denominator control and quality checks. |
| [Commercial Revenue & Customer Intelligence](commercial-intelligence/) | Can a commercial team reconcile booked sales and collected payments, measure repeat purchase behavior and target retention analysis? | Fact grain, fan-out prevention, financial reconciliation, LAG, cohort calculations, NTILE, segmentation, channel KPIs. |

## Run the complete suite

Requires Python 3.10+ with SQLite 3.25+ (standard library; no external dependencies).

```bash
python analytics-lab/run.py
```

Each case generates SQL mart CSVs, a browsable HTML dashboard and a JSON quality-check report in its own `outputs/` directory. Foreign-key, integrity, grain and reconciliation assertions fail the run on errors. Open each `outputs/dashboard.html` locally. The CSVs can be imported into Excel or Power BI; no native Power BI report is claimed.

## Architecture

Synthetic data generation → normalized SQL warehouse → analytical views → validation → CSV + HTML reports. All source data is deterministic and rebuilt in memory. SQLite is used for portability; these are not production deployments. The READMEs describe KPI definitions, scope and limitations.

#!/usr/bin/env python3
"""Execute the three synthetic analytics case studies and export reproducible reports."""
import csv, html, json, sqlite3
from pathlib import Path

ROOT = Path(__file__).resolve().parent
CASES = ["event-readiness", "healthcare-flow", "commercial-intelligence"]

def run(case):
    folder = ROOT / case
    out = folder / "outputs"
    out.mkdir(exist_ok=True)
    db = sqlite3.connect(":memory:")
    db.row_factory = sqlite3.Row
    db.execute("PRAGMA foreign_keys=ON")
    db.executescript((folder / "warehouse.sql").read_text())
    db.executescript((folder / "analytics.sql").read_text())
    checks = [dict(r) for r in db.execute("SELECT * FROM quality_checks")]
    assert checks and all(r["violations"] == 0 for r in checks), checks
    assert db.execute("PRAGMA foreign_key_check").fetchall() == []
    assert db.execute("PRAGMA integrity_check").fetchone()[0] == "ok"
    views = [r[0] for r in db.execute("SELECT name FROM sqlite_master WHERE type='view' AND name LIKE 'mart_%' ORDER BY name")]
    assert len(views) >= 3
    sections = []
    summary = {"case": case, "data": "synthetic", "checks": checks, "views": {}}
    for view in views:
        cur = db.execute("SELECT * FROM " + view)
        columns = [x[0] for x in cur.description]
        rows = cur.fetchall()
        assert rows, view
        with (out / (view + ".csv")).open("w", newline="", encoding="utf-8") as f:
            writer = csv.writer(f); writer.writerow(columns); writer.writerows(rows)
        summary["views"][view] = len(rows)
        headings = "".join("<th>"+html.escape(c.replace("_"," "))+"</th>" for c in columns)
        cells = "".join("<tr>"+"".join("<td>"+html.escape(str(x if x is not None else "—"))+"</td>" for x in row)+"</tr>" for row in rows[:24])
        sections.append(f"<section><h2>{html.escape(view[5:].replace('_',' ').title())}</h2><p>{len(rows):,} rows · first 24 shown · <a href='{view}.csv'>Download full CSV</a></p><div class='scroll'><table><thead><tr>{headings}</tr></thead><tbody>{cells}</tbody></table></div></section>")
    (out / "summary.json").write_text(json.dumps(summary, indent=2))
    title = html.escape(case.replace("-", " ").title())
    (out / "dashboard.html").write_text("""<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>"""+title+"""</title><style>body{font:15px system-ui;color:#172c3e;background:#f1f5f7;margin:0}main{max-width:1200px;margin:auto;padding:32px}header,section{background:white;border:1px solid #d5e1e8;border-radius:12px;padding:22px;margin-bottom:18px}header{background:#102f43;color:white}h1{font-size:34px;margin:8px 0}h2{margin:0}p{line-height:1.5}.scroll{overflow:auto}table{border-collapse:collapse;width:100%;font-variant-numeric:tabular-nums}th,td{padding:10px;border-bottom:1px solid #e3e9ed;text-align:left;white-space:nowrap}th{background:#e7f0f4}a{color:#146b78}small{letter-spacing:2px}</style><main><header><small>SQL ANALYTICS LAB / PORTFOLIO</small><h1>"""+title+"""</h1><p>Synthetic data only · Reproducible SQL marts · """+str(len(checks))+""" quality checks passed</p></header>"""+"".join(sections)+"</main></html>", encoding="utf-8")
    db.close()
    print(case, json.dumps(summary))
    return summary

if __name__ == "__main__":
    for case in CASES:
        run(case)

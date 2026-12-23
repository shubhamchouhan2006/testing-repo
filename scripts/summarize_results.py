"""Turn one or more Robot Framework output.xml files into a per-test CSV and a short JSON summary.

Usage:
    python scripts/summarize_results.py <output.xml> [<rerun-output.xml> ...] <outdir>

When several files are given, a later file replaces the result of any test with the same suite and name in an
earlier file, and tests that only exist in a later file are added. Each CSV row records which file it came from
(`source`: 1 = first file, 2 = second, ...), so a re-run is never hidden.

Writes:
    <outdir>/results.csv      one row per test: module, test id, name, status, kind, seconds, source, tags, message
    <outdir>/summary.json     totals per status and per module

Statuses: PASS, FAIL, NOT RUN (Robot SKIP). `kind` is "known application defect" for a FAIL on a test tagged
known-defect (the test fails on purpose until the application is fixed), otherwise empty.
"""
import csv
import json
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

from robot.api import ExecutionResult, ResultVisitor


class Collector(ResultVisitor):
    def __init__(self, source):
        self.source = source
        self.rows = {}

    def visit_test(self, test):
        parts = test.parent.longname.split(".")
        module = parts[1] if len(parts) > 1 else parts[0]
        match = re.search(r"ID:\s*(TF-[A-Z]+-\d+)", test.doc or "")
        status = {"SKIP": "NOT RUN"}.get(test.status, test.status)
        kind = "known application defect" if status == "FAIL" and "known-defect" in test.tags else ""
        key = (module, test.name)
        self.rows[key] = {
            "module": module,
            "test_id": match.group(1) if match else "",
            "name": test.name,
            "status": status,
            "kind": kind,
            "seconds": round(test.elapsedtime / 1000, 1),
            "source": self.source,
            "tags": " ".join(t for t in test.tags if t not in ("readonly", "ui")),
            "message": re.sub(r"\b(ws|prj|run|itr)_[0-9A-Za-z_]+", r"\1_<id>", (test.message or "").replace("\n", " "))[:300],
        }


def main(files, outdir):
    outdir = Path(outdir)
    outdir.mkdir(parents=True, exist_ok=True)
    merged = {}
    generator = ""
    started = ""
    for index, path in enumerate(files, start=1):
        result = ExecutionResult(path)
        collector = Collector(index)
        result.visit(collector)
        merged.update(collector.rows)
        if index == 1:
            generator = result.generator
            started = str(result.suite.starttime)
    rows = list(merged.values())
    rows.sort(key=lambda r: (r["test_id"].split("-")[1] if r["test_id"] else "", int(r["test_id"].split("-")[-1]) if r["test_id"] else 0))

    with open(outdir / "results.csv", "w", newline="", encoding="utf-8") as handle:
        writer = csv.DictWriter(handle, fieldnames=list(rows[0].keys()))
        writer.writeheader()
        writer.writerows(rows)

    totals = Counter(row["status"] for row in rows)
    per_module = defaultdict(Counter)
    for row in rows:
        per_module[row["module"]][row["status"]] += 1
    summary = {
        "first_run_started": started,
        "robot_version": generator,
        "files": [Path(f).parent.name + "/" + Path(f).name for f in files],
        "total": len(rows),
        "totals": dict(totals),
        "known_application_defects": sum(1 for r in rows if r["kind"]),
        "rerun_results_used": sum(1 for r in rows if r["source"] > 1),
        "per_module": {module: dict(counts) for module, counts in per_module.items()},
    }
    with open(outdir / "summary.json", "w", encoding="utf-8") as handle:
        json.dump(summary, handle, indent=2)
    print(json.dumps(summary, indent=2))


if __name__ == "__main__":
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    main(sys.argv[1:-1], sys.argv[-1])
